'use strict';

const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');

const PROJECT_ID = 'ecoruta-loja-rules-test';
const RULES_PATH = path.resolve(__dirname, '../../firestore.rules');

let testEnv;

test.before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: fs.readFileSync(RULES_PATH, 'utf8'),
    },
  });

  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await db.collection('barrios').doc('san-sebastian').set({
      nombreOficial: 'San Sebastián',
      estadoConfirmacion: 'confirmado',
      fuente: 'Dato de ejemplo (emulador)',
      activo: true,
    });
    await db.collection('horarios_barrio').doc('san-sebastian').set({
      barrioId: 'san-sebastian',
      turnos: [
        {
          diaSemana: 1,
          horaInicio: '07:00',
          horaFin: '09:00',
          nombreFunda: 'Funda verde (orgánicos)',
          claveColorFunda: 'verde',
        },
      ],
      estadoConfirmacion: 'confirmado',
      fuente: 'Dato de ejemplo (emulador)',
      activo: true,
    });
    await db.collection('guia_fundas').doc('verde').set({
      nombreFunda: 'Funda verde (orgánicos)',
      claveColorFunda: 'verde',
      esManejoEspecial: false,
      residuosIncluidos: ['Cáscaras de frutas'],
      residuosExcluidos: ['Botellas plásticas'],
      estadoConfirmacion: 'confirmado',
      fuente: 'Dato de ejemplo (emulador)',
      activo: true,
    });
    await db.collection('residuos_clasificados').doc('cascaras-fruta').set({
      nombre: 'Cáscaras de frutas',
      palabrasClave: ['cascaras', 'fruta'],
      disposicion: 'en_funda',
      guiaFundaId: 'verde',
      nombreFunda: 'Funda verde (orgánicos)',
      claveColorFunda: 'verde',
      estadoConfirmacion: 'confirmado',
      fuente: 'Dato de ejemplo (emulador)',
      activo: true,
    });
    await db.collection('estados_recorrido').doc('san-sebastian').set({
      barrioId: 'san-sebastian',
      estadoOperativo: 'en_recorrido',
      estadoConfirmacion: 'confirmado',
      fuente: 'Dato de ejemplo (emulador)',
      activo: true,
    });
  });
});

test.after(async () => {
  if (testEnv) {
    await testEnv.cleanup();
  }
});

test('permite lectura pública (get y list) en /barrios/{barrioId}', async () => {
  const anonDb = testEnv.unauthenticatedContext().firestore();
  try {
    await assertSucceeds(anonDb.collection('barrios').doc('san-sebastian').get());
    await assertSucceeds(anonDb.collection('barrios').get());
  } finally {
    await anonDb.terminate();
  }
});

test('deniega escrituras del cliente en /barrios/{barrioId}', async () => {
  const anonDb = testEnv.unauthenticatedContext().firestore();
  const authDb = testEnv.authenticatedContext('ciudadano-1').firestore();

  try {
    await assertFails(
      anonDb.collection('barrios').doc('nuevo').set({
        nombreOficial: 'Intento no autorizado',
        activo: true,
      })
    );
    await assertFails(
      authDb.collection('barrios').doc('san-sebastian').update({
        nombreOficial: 'Alterado',
      })
    );
    await assertFails(
      authDb.collection('barrios').doc('san-sebastian').delete()
    );
  } finally {
    await Promise.all([anonDb.terminate(), authDb.terminate()]);
  }
});

test('permite solo get público y deniega list/write en /horarios_barrio/{barrioId}', async () => {
  const anonDb = testEnv.unauthenticatedContext().firestore();
  const authDb = testEnv.authenticatedContext('ciudadano-1').firestore();

  try {
    await assertSucceeds(
      anonDb.collection('horarios_barrio').doc('san-sebastian').get()
    );
    await assertFails(anonDb.collection('horarios_barrio').get());
    await assertFails(
      anonDb.collection('horarios_barrio').doc('nuevo').set({
        barrioId: 'nuevo',
        activo: true,
      })
    );
    await assertFails(
      authDb.collection('horarios_barrio').doc('san-sebastian').update({
        activo: false,
      })
    );
    await assertFails(
      authDb.collection('horarios_barrio').doc('san-sebastian').delete()
    );
  } finally {
    await Promise.all([anonDb.terminate(), authDb.terminate()]);
  }
});

test('permite lectura pública (get y list) y deniega escrituras en /guia_fundas y /residuos_clasificados', async () => {
  const anonDb = testEnv.unauthenticatedContext().firestore();
  const authDb = testEnv.authenticatedContext('ciudadano-1').firestore();

  try {
    await assertSucceeds(anonDb.collection('guia_fundas').doc('verde').get());
    await assertSucceeds(anonDb.collection('guia_fundas').get());
    await assertSucceeds(
      anonDb.collection('residuos_clasificados').doc('cascaras-fruta').get()
    );
    await assertSucceeds(anonDb.collection('residuos_clasificados').get());

    await assertFails(
      anonDb.collection('guia_fundas').doc('nueva').set({
        nombreFunda: 'Funda inventada',
        activo: true,
      })
    );
    await assertFails(
      authDb.collection('guia_fundas').doc('verde').update({
        activo: false,
      })
    );
    await assertFails(
      authDb.collection('residuos_clasificados').doc('nuevo').set({
        nombre: 'Residuo inventado',
        activo: true,
      })
    );
    await assertFails(
      authDb
          .collection('residuos_clasificados')
          .doc('cascaras-fruta')
          .delete()
    );
  } finally {
    await Promise.all([anonDb.terminate(), authDb.terminate()]);
  }
});

test('permite solo get público y deniega list/write en /estados_recorrido/{barrioId}', async () => {
  const anonDb = testEnv.unauthenticatedContext().firestore();
  const authDb = testEnv.authenticatedContext('ciudadano-1').firestore();

  try {
    await assertSucceeds(
      anonDb.collection('estados_recorrido').doc('san-sebastian').get()
    );
    await assertFails(anonDb.collection('estados_recorrido').get());
    await assertFails(
      anonDb.collection('estados_recorrido').doc('nuevo').set({
        barrioId: 'nuevo',
        estadoOperativo: 'en_recorrido',
        activo: true,
      })
    );
    await assertFails(
      authDb.collection('estados_recorrido').doc('san-sebastian').update({
        estadoOperativo: 'completado',
      })
    );
    await assertFails(
      authDb.collection('estados_recorrido').doc('san-sebastian').delete()
    );
  } finally {
    await Promise.all([anonDb.terminate(), authDb.terminate()]);
  }
});

test('deniega lectura y escritura en cualquier otra colección', async () => {
  const anonDb = testEnv.unauthenticatedContext().firestore();
  const authDb = testEnv.authenticatedContext('ciudadano-1').firestore();

  try {
    await assertFails(anonDb.collection('preferencias').doc('u1').get());
    await assertFails(
      authDb
          .collection('preferencias')
          .doc('u1')
          .set({ barrioId: 'san-sebastian' })
    );
  } finally {
    await Promise.all([anonDb.terminate(), authDb.terminate()]);
  }
});
