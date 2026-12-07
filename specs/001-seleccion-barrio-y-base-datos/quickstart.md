# Quickstart y validación: Selección manual de barrio

**Feature**: `001-seleccion-barrio-y-base-datos` | **Plan**: [plan.md](./plan.md)

Guía para preparar el entorno y comprobar de punta a punta que la funcionalidad cumple la [spec](./spec.md). Los detalles de datos y textos están en [data-model.md](./data-model.md) y en [contracts/](./contracts/).

## 1. Requisitos previos

- Flutter estable (≥ 3.24) con Dart ≥ 3.5: `flutter --version`
- Android Studio con un emulador Android (API ≥ 24) o Xcode con un simulador iOS (≥ 13)
- Node.js ≥ 18 y Firebase CLI: `npm install -g firebase-tools`
- Java 11 o superior (para el emulador de Firestore)
- FlutterFire CLI: `dart pub global activate flutterfire_cli`

## 2. Preparación

```powershell
flutter create --platforms=android,ios --org ec.gob.loja.ecoruta --project-name ecoruta_loja .
flutter pub get
Push-Location firebase; npm install; Pop-Location
firebase emulators:start --only firestore
# En otra terminal, cargar la semilla solo contra el emulador:
$env:FIRESTORE_EMULATOR_HOST="127.0.0.1:8080"; Push-Location firebase; npm run seed; Pop-Location
```

- Para desarrollo, la app se conecta al emulador con `--dart-define=USAR_EMULADOR=true` (si aún no existe proyecto en Firebase Console, puede usarse una configuración mínima local de emulador en `lib/firebase_options.dart` antes de ejecutar `flutterfire configure`).
- Los datos semilla del emulador llevan `fuente: "Dato de ejemplo (emulador)"` y **nunca** se cargan en producción.

## 3. Compuertas automáticas (obligatorias antes de dar la tarea por terminada)

```powershell
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
firebase emulators:exec --only firestore "cd firebase && npm test"
```

Resultado esperado: todas terminan con código 0.

## 4. Escenarios de validación manual (en emulador o dispositivo, no en web)

Ejecuta `flutter run --dart-define=USAR_EMULADOR=true` con el emulador de Firestore encendido.

| # | Escenario | Pasos | Resultado esperado | Requisitos |
|---|-----------|-------|--------------------|-----------|
| 1 | Primer uso sin cuenta ni GPS | Instalación limpia, ubicación desactivada, abrir app y completar selección de barrio | Abre directamente "Selección de barrio"; no pide cuenta ni ubicación; lista visible en ≤ 3 s y flujo completo hasta ficha confirmada en ≤ 30 s | FR-001, FR-002, FR-002a, SC-001, SC-006 |
| 2 | Búsqueda tolerante | Escribir `"  SAN SEBASTIAN "` | Aparece "San Sebastián" | FR-003 |
| 3 | Búsqueda por parroquia o nombre alternativo | Escribir una parroquia o un nombre alternativo de la semilla | Aparece el barrio con su **nombre oficial** | FR-003 |
| 4 | Selección y trazabilidad | Elegir un barrio vigente | Ficha con fuente, "Actualizado el …" e indicador "Información municipal confirmada" | FR-006, SC-003 |
| 5 | Persistencia | Cerrar la app por completo y abrirla de nuevo | Muestra el mismo barrio activo sin volver a buscar | FR-004, SC-002 |
| 6 | Cambio de barrio | "Cambiar barrio", elegir otro, reiniciar la app | Se mantiene el nuevo barrio (≤ 3 pasos) | FR-005, SC-002 |
| 7 | Sin conexión con caché | Tras el escenario 4, activar modo avión y reabrir | Indicador "Datos guardados sin conexión", fuente y fecha originales, botón "Reintentar" | FR-007, FR-008 |
| 8 | Sin conexión sin datos | Borrar datos de la app, modo avión, abrir | "No tienes conexión y aún no hay barrios guardados…" + "Reintentar"; no aparecen barrios de ejemplo | FR-010, FR-011 |
| 9 | Tiempo agotado | Pausar el emulador de Firestore (o bloquear el puerto) y abrir | A los 10 s como máximo: error accionable o caché identificada | FR-011a, SC-006 |
| 10 | Datos vencidos, no confirmados o incompletos | Seleccionar los barrios de la semilla con `actualizadoEl` > 90 días, `no_confirmado` o sin `fuente` | El indicador correspondiente (icono + texto); no se inventan campos | FR-009, FR-013 |
| 11 | Barrio ya no vigente | Con un barrio guardado, poner `activo: false` en el emulador y reabrir | Aviso "… ya no figura en el catálogo vigente…", sin datos anteriores; la preferencia se conserva hasta elegir otro | FR-005a |
| 12 | Búsqueda sin resultados | Escribir `"Barrio Inexistente"` | Mensaje de no encontrado + "Limpiar búsqueda", sin sugerir barrios vecinos | FR-011 (estado 5) |
| 13 | Accesibilidad | Activar TalkBack/VoiceOver y texto al 200 %; repetir los escenarios 1–6 | Todo se puede enfocar y se anuncia; los estados se anuncian solos; no hay texto recortado | FR-014, SC-005 |

## 5. Verificación de reglas de seguridad

Las pruebas de `firebase/test/firestore.rules.test.js` deben confirmar el [contrato de Firestore](./contracts/firestore-barrios.md#reglas-de-seguridad-contrato-de-firestorerules):

- Lectura pública de `/barrios/{id}`: permitida.
- Escritura desde el cliente: denegada.
- Otras rutas: denegadas.
