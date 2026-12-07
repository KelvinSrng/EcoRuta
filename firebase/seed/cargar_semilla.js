'use strict';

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

const emulatorHost = process.env.FIRESTORE_EMULATOR_HOST;
if (!emulatorHost) {
  console.error(
    'Error: FIRESTORE_EMULATOR_HOST no está definido. ' +
      'Este script solo puede ejecutarse contra el emulador local de Firestore.'
  );
  process.exit(1);
}

const projectId = process.env.GCLOUD_PROJECT || 'ecoruta-loja-dev';
const baseUrl =
  `http://${emulatorHost}/v1/projects/${projectId}` +
  '/databases/(default)/documents';

const barrios = JSON.parse(
  fs.readFileSync(path.join(__dirname, 'barrios.seed.json'), 'utf8')
);
const horarios = JSON.parse(
  fs.readFileSync(path.join(__dirname, 'horarios.seed.json'), 'utf8')
);
const guiaFundas = JSON.parse(
  fs.readFileSync(path.join(__dirname, 'guia_fundas.seed.json'), 'utf8')
);
const residuos = JSON.parse(
  fs.readFileSync(
    path.join(__dirname, 'residuos_clasificados.seed.json'),
    'utf8'
  )
);
const estadosRecorrido = JSON.parse(
  fs.readFileSync(path.join(__dirname, 'estados_recorrido.seed.json'), 'utf8')
);

async function main() {
  const ahoraMs = Date.now();
  for (const barrio of barrios) {
    await patchFirestoreDocument({
      baseUrl,
      token: 'owner',
      coleccion: 'barrios',
      id: barrio.id,
      fields: toBarrioFields(barrio, null),
    });
  }
  for (const horario of horarios) {
    await patchFirestoreDocument({
      baseUrl,
      token: 'owner',
      coleccion: 'horarios_barrio',
      id: horario.barrioId,
      fields: toHorarioFields(horario, null),
    });
  }
  for (const categoria of guiaFundas) {
    await patchFirestoreDocument({
      baseUrl,
      token: 'owner',
      coleccion: 'guia_fundas',
      id: categoria.id,
      fields: toGuiaFundaFields(categoria, null),
    });
  }
  for (const residuo of residuos) {
    await patchFirestoreDocument({
      baseUrl,
      token: 'owner',
      coleccion: 'residuos_clasificados',
      id: residuo.id,
      fields: toResiduoFields(residuo, null),
    });
  }
  for (const estado of estadosRecorrido) {
    await patchFirestoreDocument({
      baseUrl,
      token: 'owner',
      coleccion: 'estados_recorrido',
      id: estado.barrioId,
      fields: toEstadoRecorridoFields(estado, ahoraMs),
    });
  }
  console.log(
    `Cargados ${barrios.length} barrios, ${horarios.length} horarios, ` +
      `${guiaFundas.length} categorías de guía, ${residuos.length} residuos ` +
      `y ${estadosRecorrido.length} estados de recorrido en emulador (${emulatorHost}).`
  );
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
