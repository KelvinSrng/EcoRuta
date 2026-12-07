'use strict';

const crypto = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const {
  toBarrioFields,
  toHorarioFields,
  toGuiaFundaFields,
  toResiduoFields,
  toEstadoRecorridoFields,
  patchFirestoreDocument,
} = require('./serializadores_firestore');

function base64Url(input) {
  return Buffer.from(input)
    .toString('base64')
    .replaceAll('+', '-')
    .replaceAll('/', '_')
    .replace(/=+$/g, '');
}

async function obtenerTokenDesdeServiceAccount(rutaCredencial) {
  const contenido = JSON.parse(fs.readFileSync(rutaCredencial, 'utf8'));
  const { client_email: email, private_key: privateKey, token_uri: tokenUri } =
    contenido;
  if (!email || !privateKey) {
    throw new Error(
      'El archivo JSON de cuenta de servicio no contiene client_email o private_key.'
    );
  }

  const ahoraSec = Math.floor(Date.now() / 1000);
  const header = base64Url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claimSet = base64Url(
    JSON.stringify({
      iss: email,
      scope: 'https://www.googleapis.com/auth/datastore',
      aud: tokenUri || 'https://oauth2.googleapis.com/token',
      iat: ahoraSec,
      exp: ahoraSec + 3600,
    })
  );
  const sinFirma = `${header}.${claimSet}`;
  const firma = crypto
    .createSign('RSA-SHA256')
    .update(sinFirma)
    .sign(privateKey);
  const jwt = `${sinFirma}.${base64Url(firma)}`;

  const respuesta = await fetch(
    tokenUri || 'https://oauth2.googleapis.com/token',
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        assertion: jwt,
      }),
    }
  );
  if (!respuesta.ok) {
    const body = await respuesta.text();
    throw new Error(
      `Error al autenticar cuenta de servicio (${respuesta.status}): ${body}`
    );
  }
  const datos = await respuesta.json();
  if (!datos.access_token) {
    throw new Error('La respuesta OAuth2 no incluyó access_token.');
  }
  return {
    token: datos.access_token,
    projectId: contenido.project_id,
  };
}

async function main() {
  const rutaCredencial =
    process.env.GOOGLE_APPLICATION_CREDENTIALS || process.argv[2];
  if (!rutaCredencial) {
    console.error(
      'Error: define GOOGLE_APPLICATION_CREDENTIALS o pasa la ruta de la clave ' +
        'Service Account JSON (fuera del repositorio).\n' +
        'Ejemplo PowerShell:\n' +
        '  $env:GOOGLE_APPLICATION_CREDENTIALS="C:\\ruta\\fuera-repo\\ecoruta-adminsdk.json"\n' +
        '  npm --prefix firebase run seed:prod'
    );
    process.exit(1);
  }
  if (!fs.existsSync(rutaCredencial)) {
    console.error(`Error: no existe el archivo ${rutaCredencial}`);
    process.exit(1);
  }

  const { token, projectId: projectFromCred } =
    await obtenerTokenDesdeServiceAccount(rutaCredencial);
  const projectId =
    process.env.FIREBASE_PROJECT_ID || projectFromCred || 'ecoruta-loja';

  const catalogo = JSON.parse(
    fs.readFileSync(path.join(__dirname, 'produccion_loja.json'), 'utf8')
  );
  const ahoraMs = Date.now();
  const ahoraIso = new Date(ahoraMs).toISOString();
  const fuenteDefecto = catalogo.fuenteGeneral;

  const baseUrl =
    `https://firestore.googleapis.com/v1/projects/${projectId}` +
    '/databases/(default)/documents';

  for (const barrio of catalogo.barrios) {
    await patchFirestoreDocument({
      baseUrl,
      token,
      coleccion: 'barrios',
      id: barrio.id,
      fields: toBarrioFields(
        { ...barrio, fuente: barrio.fuente || fuenteDefecto },
        ahoraIso
      ),
    });
  }
  for (const horario of catalogo.horarios) {
    await patchFirestoreDocument({
      baseUrl,
      token,
      coleccion: 'horarios_barrio',
      id: horario.barrioId,
      fields: toHorarioFields(
        { ...horario, fuente: horario.fuente || fuenteDefecto },
        ahoraIso
      ),
    });
  }
  for (const categoria of catalogo.guiaFundas) {
    await patchFirestoreDocument({
      baseUrl,
      token,
      coleccion: 'guia_fundas',
      id: categoria.id,
      fields: toGuiaFundaFields(
        { ...categoria, fuente: categoria.fuente || fuenteDefecto },
        ahoraIso
      ),
    });
  }
  for (const residuo of catalogo.residuos) {
    await patchFirestoreDocument({
      baseUrl,
      token,
      coleccion: 'residuos_clasificados',
      id: residuo.id,
      fields: toResiduoFields(
        { ...residuo, fuente: residuo.fuente || fuenteDefecto },
        ahoraIso
      ),
    });
  }
  for (const estado of catalogo.estadosRecorrido) {
    await patchFirestoreDocument({
      baseUrl,
      token,
      coleccion: 'estados_recorrido',
      id: estado.barrioId,
      fields: toEstadoRecorridoFields(
        { ...estado, fuente: estado.fuente || fuenteDefecto },
        ahoraMs
      ),
    });
  }

  console.log(
    `Catálogo cargado en Cloud Firestore (${projectId}): ` +
      `${catalogo.barrios.length} barrios, ${catalogo.horarios.length} horarios, ` +
      `${catalogo.guiaFundas.length} categorías de guía, ${catalogo.residuos.length} residuos ` +
      `y ${catalogo.estadosRecorrido.length} estados de recorrido.`
  );
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
