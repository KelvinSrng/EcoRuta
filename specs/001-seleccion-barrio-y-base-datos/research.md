# Research: Selección manual de barrio y base de consulta ciudadana

**Feature**: `001-seleccion-barrio-y-base-datos` | **Date**: 2026-11-26 | **Plan**: [plan.md](./plan.md)

Este documento resuelve las incógnitas técnicas del plan. Cada decisión respeta la constitución v2.1.0 (Flutter + Dart, Firebase Cloud Firestore, sin cuenta obligatoria, sin GPS, trazabilidad de datos).

---

## R1. Estructura del catálogo de barrios en Cloud Firestore

- **Decision**: Una colección raíz `barrios`, con un documento por barrio y su ID estable (slug, por ejemplo `san-sebastian`). Cada documento guarda `nombreOficial`, `parroquia`, `nombresAlternativos[]`, `estadoConfirmacion`, `fuente`, `actualizadoEl` y `activo`. Los barrios retirados se marcan con `activo: false` y no se borran.
- **Rationale**: El catálogo es pequeño (cientos de documentos como máximo) y casi no cambia. Al no borrar documentos, la app puede saber que un barrio guardado "ya no está vigente" (FR-005a) sin confundirlo con un error. Un ID estable evita perder la preferencia si se corrige el nombre.
- **Alternatives considered**:
  - *Un solo documento con todo el catálogo*: tiene el límite de 1 MiB y obliga a reescribirlo entero con cada cambio.
  - *Borrar los barrios retirados*: no permite distinguir entre "retirado" y "falla de datos".
  - *Subcolecciones por parroquia*: complica la búsqueda global sin ningún beneficio a esta escala.

## R2. Estrategia de lectura, tiempo límite (10 s) y uso de la caché offline

- **Decision**:
  1. Persistencia offline de Firestore activada (es lo predeterminado en Android/iOS; se declara explícitamente en `Settings`).
  2. Se consulta primero al servidor (`GetOptions(source: Source.server)`) con `where('activo', isEqualTo: true)` y un `timeout` de **10 s**.
  3. Si hay error `unavailable`, otro error o se agota el tiempo, se intenta `Source.cache`.
  4. Con datos en caché, el estado es **`guardadoSinConexion`** (o `errorConCache`) y se ofrece "Reintentar". Sin caché, el estado es **`sinConexionSinDatos`** o **`error`**.
  5. El origen se toma de `QuerySnapshot.metadata.isFromCache`, no de suposiciones.
- **Rationale**: Cumple FR-011a y SC-006 (≤ 3 s normal, corte a los 10 s). Mostrar "Datos guardados sin conexión" se basa en una señal real del SDK (Principio II). La pregunta 4 de la aclaración eligió la opción B (servidor primero), no la caché primero.
- **Alternatives considered**:
  - *`get()` por defecto*: no deja controlar el tiempo de espera ni distinguir bien el origen.
  - *`snapshots()` en tiempo real*: no hace falta para un catálogo que casi no cambia y agrega listeners y consumo de batería.
  - *Paquete `connectivity_plus`*: no garantiza que haya internet de verdad. Se descarta por YAGNI; el código de error del SDK basta.

## R3. Diferencia entre "sin conexión" y "error"

- **Decision**: `FirebaseException.code == 'unavailable'` se trata como **sin conexión**. Un `TimeoutException` (10 s) se trata como **servicio lento o no disponible** (estado `error`). Cualquier otro código (`permission-denied`, `internal`, etc.) también es `error`. En todos los casos se intenta la caché antes de mostrar el estado final.
- **Rationale**: Los mensajes en español son distintos ("No tienes conexión" vs. "No pudimos consultar el catálogo") y cada uno lleva a una acción útil (FR-011).
- **Alternatives considered**: Un único estado de error genérico. Se descarta porque no cumple los estados 2–4 de FR-011.

## R4. Búsqueda tolerante a tildes, mayúsculas y espacios

- **Decision**: La búsqueda se hace **en el cliente**, en memoria, sobre el catálogo ya cargado. Una función pura `normalizarTexto()` pasa a minúsculas, quita espacios de los extremos, junta espacios repetidos y reemplaza `á é í ó ú ü ñ` por `a e i o u u n`. Hay coincidencia si el texto normalizado de la búsqueda **está contenido** en `nombreOficial`, `parroquia` o algún elemento de `nombresAlternativos`. El resultado siempre muestra `nombreOficial` (FR-003).
- **Rationale**: Firestore no tiene búsqueda de texto completo ni por subcadenas sin tildes. Con cientos de registros, filtrar en memoria es instantáneo y funciona sin conexión. Una función pura de unas pocas líneas evita sumar una dependencia (Principio VII).
- **Alternatives considered**:
  - *Algolia/Typesense*: es un servicio extra prohibido por YAGNI (Principio VII).
  - *Campos `keywords[]` precalculados en Firestore*: añaden mantenimiento administrativo sin beneficio a esta escala.
  - *Paquete `diacritic`*: es una dependencia innecesaria.

## R5. Reglas de vigencia, completitud y confirmación

- **Decision**: Una función pura de dominio `evaluarFiabilidad(barrio, ahora)` devuelve, en orden de prioridad:
  1. `incompleto`: falta `fuente` o `actualizadoEl`, o `actualizadoEl` está más de 1 día en el futuro (dato inconsistente).
  2. `noConfirmado`: `estadoConfirmacion != 'confirmado'`.
  3. `vencido`: `ahora - actualizadoEl > 90 días`.
  4. `vigente`: en cualquier otro caso.

  El origen (servidor o caché) es otra dimensión, independiente de esta. La fecha mostrada es siempre `actualizadoEl`, nunca la fecha del teléfono (FR-008).
- **Rationale**: Aplica la aclaración Q1 (90 días) y el caso borde de registros incompletos. Se puede probar con un reloj inyectado.
- **Alternatives considered**: Calcular la vigencia en el servidor con Cloud Functions. Está prohibido sin necesidad documentada (Principio VII) y no funciona sin conexión.

## R6. Persistencia local de la preferencia de barrio

- **Decision**: Se usa `shared_preferences` con la clave versionada `ecoruta.barrio_activo.v1`. El valor es un JSON `{ "barrioId", "nombreRespaldo", "seleccionadoEl" }`. Si el JSON no se puede leer o no tiene `barrioId`, se descarta y se borra, y se vuelve a la selección (caso borde de preferencia corrupta). Cuando el barrio ya no está vigente, **no se borra** (FR-005a).
- **Rationale**: Son datos simples, sin información personal sensible. La constitución indica almacenamiento local para preferencias simples. `flutter_secure_storage` no hace falta porque no hay secretos.
- **Alternatives considered**:
  - *Guardar la preferencia en Firestore*: requeriría identificar al usuario, lo que contradice FR-012 y el Principio IV.
  - *Hive/Isar/sqflite*: son demasiado para un solo valor.

## R7. Manejo de estado y arquitectura de la app

- **Decision**: `flutter_riverpod`, con controladores `AsyncNotifier` (`CatalogoBarriosController`, `BarrioActivoController`). Los repositorios se exponen como providers detrás de interfaces abstractas: `CatalogoBarriosRepository` y `PreferenciaBarrioStore`.
- **Rationale**: Los `overrides` de providers facilitan las pruebas de widgets con dobles de prueba. Separa los datos de Firestore, la persistencia local y los futuros proveedores de demostración (Principio VII y spec 005). Es una sola dependencia, muy usada y bien mantenida.
- **Alternatives considered**:
  - *`ChangeNotifier` + `provider`*: es válido, pero inyectar dobles de prueba es menos ergonómico.
  - *BLoC*: tiene más código repetitivo del necesario para esta funcionalidad.

## R8. Seguridad: reglas de Firestore

- **Decision**: `firestore.rules` permite `get` y `list` públicos solo en `/barrios/{id}` y `allow write: if false` en todo lo demás. Además, una regla por defecto niega cualquier otra ruta. El catálogo se carga con credenciales administrativas fuera de la app (consola de Firebase o script admin), nunca desde el cliente.
- **Rationale**: Mínimo privilegio, como exige la constitución en *Technology Stack & Constraints*. La app ciudadana solo lee.
- **Alternatives considered**: Exigir autenticación anónima para leer. Se descarta porque agrega Firebase Auth sin necesidad (Principio VII). La lectura pública queda limitada a un catálogo municipal que no es sensible.

## R9. Pruebas de reglas e índices con el emulador

- **Decision**: **Firebase Local Emulator Suite** (Firestore), con pruebas de reglas en `firebase/test/firestore.rules.test.js` usando `@firebase/rules-unit-testing` y ejecutadas con `firebase emulators:exec`. Los datos semilla de desarrollo (`firebase/seed/barrios.seed.json`) se cargan solo en el emulador y están marcados como `fuente: "Dato de ejemplo (emulador)"`.
- **Rationale**: Es la compuerta 4 de *Validaciones automatizadas mínimas*. Los datos semilla nunca llegan al proyecto de producción (Principio III).
- **Alternatives considered**: Probar las reglas a mano en la consola. No es repetible ni automatizable.

## R10. Accesibilidad, idioma y diseño móvil

- **Decision**:
  - Idioma fijo `es` (locale `es_EC`), con `flutter_localizations` para los textos de Material y `intl` para fechas ("12 de noviembre de 2026").
  - Todos los textos visibles en `lib/core/textos/textos_es.dart`.
  - Los indicadores de estado usan el widget `IndicadorEstadoDato` (icono + texto + color) con `Semantics(liveRegion: true)` para que se anuncien los cambios.
  - Áreas táctiles de al menos 48×48 dp, `SafeArea` y pruebas de widgets con `textScaler` de 2.0.
- **Rationale**: Cumple el Principio I, FR-013, FR-014 y SC-005.
- **Alternatives considered**: Archivos ARB multilenguaje. Se dejan para más adelante: hoy solo se exige español.

## R11. Observabilidad

- **Decision**: Solo registros de depuración con `dart:developer` `log()`, sin datos personales ni ID de barrio en compilaciones de producción. No se usan Analytics ni Crashlytics.
- **Rationale**: El Principio VII prohíbe Analytics/Crashlytics sin necesidad documentada, y la sección de higiene prohíbe datos personales en los registros.
- **Alternatives considered**: Firebase Crashlytics. Se reevaluará en una enmienda o spec futura si aparece la necesidad.

---

**Resultado**: No quedan elementos `NEEDS CLARIFICATION` en el contexto técnico.
