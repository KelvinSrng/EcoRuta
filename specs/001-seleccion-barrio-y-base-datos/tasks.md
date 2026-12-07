---

description: "Lista de tareas ejecutables para Selección manual de barrio de Loja y base de consulta ciudadana con trazabilidad de datos"
---

# Tasks: Selección manual de barrio de Loja y base de consulta ciudadana con trazabilidad de datos

**Input**: Documentos de diseño en `/specs/001-seleccion-barrio-y-base-datos/`
**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [contracts/](./contracts/), [quickstart.md](./quickstart.md)

**Tests**: Se incluyen tareas de pruebas unitarias, de *widgets*, de integración y de reglas de seguridad porque la Constitución v2.1.0 exige `flutter test` y validación de `firestore.rules` con Firebase Local Emulator Suite como compuertas obligatorias.

**Organization**: Las tareas se agrupan por historia de usuario (`US1`, `US2`, `US3`) para permitir implementación y validación independientes de cada incremento.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Puede ejecutarse en paralelo (archivos distintos, sin dependencia de tareas incompletas).
- **[Story]**: Historia de usuario a la que pertenece la tarea (`[US1]`, `[US2]`, `[US3]`), únicamente en fases de historias.
- Todas las tareas incluyen rutas exactas de archivos en el repositorio.

## Path Conventions

- Proyecto Flutter único en la raíz del repositorio (`lib/`, `test/`, `integration_test/`) y configuración Firebase en la raíz (`firebase.json`, `firestore.rules`, `firestore.indexes.json`, `firebase/`).

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Inicializar el proyecto Flutter + Dart estricto y la estructura local de Firebase Cloud Firestore y emulador.

- [X] T001 Initialize Flutter mobile project structure (`android/`, `ios/`, `lib/`, `test/`) via `flutter create` and configure dependencies (`firebase_core`, `cloud_firestore`, `shared_preferences`, `flutter_riverpod`, `intl`, `flutter_localizations`, `flutter_lints`, `fake_cloud_firestore`, `mocktail`, `integration_test`) in `pubspec.yaml`
- [X] T002 [P] Configure strict Dart/Flutter static analysis (`flutter_lints`, strict-casts/inference/raw-types, disallowing unjustified `dynamic` in domain) in `analysis_options.yaml`
- [X] T003 [P] Configure Firebase project manifest and Firestore emulator settings in `firebase.json` and `firestore.indexes.json`
- [X] T004 [P] Define least-privilege public read-only security rules for `/barrios/{barrioId}` and deny all client writes and other paths in `firestore.rules`
- [X] T005 [P] Configure Node rules-testing workspace (`@firebase/rules-unit-testing`) in `firebase/package.json` and emulator-only seed catalog marked with `fuente: "Dato de ejemplo (emulador)"` (including valid, >90-day stale, `no_confirmado`, incomplete, and `activo: false` barrios) in `firebase/seed/barrios.seed.json`
- [X] T006 Configure FlutterFire client options (without server secrets, supporting local emulator-only `FirebaseOptions` fallback before remote setup) in `lib/firebase_options.dart` and environment switch `--dart-define=USAR_EMULADOR=true` bootstrap in `lib/main.dart`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Infraestructura compartida, modelos de dominio con trazabilidad tipada, contratos base y compuertas de reglas que bloquean todas las historias.

**⚠️ CRITICAL**: Ninguna historia de usuario (`US1`–`US3`) puede comenzar hasta completar esta fase.

- [X] T007 [P] Create centralized Loja Spanish UI strings for all labels, metadata, and exception states in `lib/core/textos/textos_es.dart`
- [X] T008 [P] Implement pure accent-, case-, and whitespace-insensitive normalization helper `normalizarTexto()` in `lib/core/texto/normalizar_texto.dart`
- [X] T009 [P] Implement Spanish date formatter (`d 'de' MMMM 'de' y` for `es_EC`) in `lib/core/fecha/formato_fecha.dart` and injectable clock abstraction in `lib/core/reloj/reloj.dart`
- [X] T010 [P] Define Material mobile theme with WCAG-compliant contrast, support colors paired with icons/text, and ≥48×48 dp touch target metrics in `lib/core/tema/tema_app.dart`
- [X] T011 [P] Define immutable domain model `Barrio` and `EstadoConfirmacion` enum in `lib/features/barrios/domain/barrio.dart`
- [X] T012 [P] Define provenance enum `OrigenDato` (`servidor`, `cache` — without `demo`) in `lib/features/barrios/domain/origen_dato.dart` and reliability enum + pure `evaluarFiabilidad(barrio, ahora)` skeleton in `lib/features/barrios/domain/fiabilidad.dart`
- [X] T013 [P] Define `BarrioConsultado` composite entity in `lib/features/barrios/domain/barrio_consultado.dart` and `PreferenciaBarrioUsuario` entity in `lib/features/barrios/domain/preferencia_barrio_usuario.dart`
- [X] T014 [P] Define sealed UI state hierarchies `EstadoConsultaBarrio` in `lib/features/barrios/domain/estado_consulta_barrio.dart` and `EstadoBarrioActivo` in `lib/features/barrios/domain/estado_barrio_activo.dart`
- [X] T015 [P] Define abstract repository contracts `CatalogoBarriosRepository` in `lib/features/barrios/domain/catalogo_barrios_repository.dart` and `PreferenciaBarrioStore` in `lib/features/barrios/domain/preferencia_barrio_store.dart`
- [X] T016 [P] Write unit tests for `BarrioFirestoreMapper` (valid document, missing optional `parroquia`, missing `fuente`/`actualizadoEl`, unknown `estadoConfirmacion`, missing `nombreOficial` discarded) in `test/features/barrios/data/barrio_firestore_mapper_test.dart`
- [X] T017 Implement `BarrioFirestoreMapper` handling optional fields, unknown confirmation states as `noConfirmado`, and discarding entries without `nombreOficial` in `lib/features/barrios/data/barrio_firestore_mapper.dart` (depends on T011, T016)
- [X] T018 Configure Riverpod dependency providers skeleton (including temporary in-memory `PreferenciaBarrioStore` binding for standalone US1 MVP until T035) in `lib/features/barrios/application/providers.dart` and root `MaterialApp` (`es_EC`, `SafeArea`, theme, routes) in `lib/app.dart` (depends on T007, T010, T015)
- [X] T019 [P] Create shared test fixtures (`Dato de ejemplo` labeled) in `test/fixtures/barrios_fixture.dart`, unit tests for `normalizarTexto()` in `test/core/normalizar_texto_test.dart`, and security rules tests (`get`/`list` allowed on `/barrios/{id}`, all writes and other paths denied) in `firebase/test/firestore.rules.test.js`

**Checkpoint**: Fundación lista — el proyecto compila, las reglas de Firestore pasan en el emulador y pueden iniciar las historias de usuario.

---

## Phase 3: User Story 1 - Búsqueda y selección manual de barrio sin registro ni ubicación (Priority: P1) 🎯 MVP

**Goal**: Permitir a cualquier persona buscar y seleccionar su barrio manualmente desde el primer uso, sin crear cuenta ni conceder permiso de ubicación, mostrando su nombre oficial, parroquia (si existe), fuente oficial y fecha de actualización con soporte completo de lector de pantalla.

**Independent Test**: Abrir la app en instalación limpia sin cuenta ni ubicación → entra directo a selección → buscar `"  san sebastian "` o por parroquia/nombre alternativo → seleccionar barrio → ver ficha activa con fuente oficial, `"Actualizado el …"` e indicador `"Información municipal confirmada"` operable con lector de pantalla.

### Tests for User Story 1

> **NOTE: Escribir primero estas pruebas y verificar que fallen antes de completar la implementación**

- [X] T020 [P] [US1] Write unit tests for `BuscadorBarrios` (partial match on `nombreOficial`, `parroquia`, `nombresAlternativos`, ignoring accents/case/spaces, returning official name, zero invented aliases, and <100 ms filter benchmark across 500 barrios) in `test/features/barrios/domain/buscador_barrios_test.dart`
- [X] T021 [P] [US1] Write widget tests for `SeleccionBarrioScreen` and `BarrioActivoScreen` covering direct first-use entry without auth/GPS, search filtering, selection tap guard, visible source/date metadata, and `Semantics` labels (with and without `parroquia`) in `test/features/barrios/presentation/seleccion_barrio_screen_test.dart`

### Implementation for User Story 1

- [X] T022 [P] [US1] Implement pure search filter and alphabetical sorter `BuscadorBarrios` using `normalizarTexto()` in `lib/features/barrios/domain/buscador_barrios.dart`
- [X] T023 [US1] Implement Firestore catalog repository base query (`where('activo', isEqualTo: true)`, `Settings(persistenceEnabled: true)`, `metadata.isFromCache` mapping) in `lib/features/barrios/data/catalogo_barrios_firestore.dart`
- [X] T024 [US1] Implement `CatalogoBarriosController` (`AsyncNotifier`) exposing catalog state and filtered search results in `lib/features/barrios/application/catalogo_barrios_controller.dart` and wire repository provider in `lib/features/barrios/application/providers.dart`
- [X] T025 [US1] Implement initial `BarrioActivoController` handling `SinSeleccion` → `Activo` selection (via injected `PreferenciaBarrioStore`, using temporary in-memory store in US1) with double-tap guard while saving in `lib/features/barrios/application/barrio_activo_controller.dart`
- [X] T026 [P] [US1] Build accessible `IndicadorEstadoDato` widget pairing icon, text, color, and `Semantics` (confirmed/origin/reliability badges) in `lib/features/barrios/presentation/widgets/indicador_estado_dato.dart`
- [X] T027 [P] [US1] Build `CampoBusquedaBarrio` widget with `"Buscar barrio"` label, `"Nombre, parroquia o sector"` hint, and accessible clear button in `lib/features/barrios/presentation/widgets/campo_busqueda_barrio.dart`
- [X] T028 [P] [US1] Build `ItemBarrio` list tile widget (≥48×48 dp touch target, official name, optional parroquia, status indicator, explicit `Semantics` announcement) in `lib/features/barrios/presentation/widgets/item_barrio.dart`
- [X] T029 [US1] Build `SeleccionBarrioScreen` (`/seleccion-barrio`) with `SafeArea`, single-column scrollable list, search bar, and selection handler in `lib/features/barrios/presentation/seleccion_barrio_screen.dart` (depends on T024, T025, T026, T027, T028)
- [X] T030 [US1] Build initial `BarrioActivoScreen` (`/`) displaying active barrio name, optional parroquia, `"Fuente: {fuente}"`, `"Actualizado el …"`, and confirmed badge in `lib/features/barrios/presentation/barrio_activo_screen.dart` (depends on T025, T026)

**Checkpoint**: US1 es completamente funcional y verificable de forma independiente (MVP navegable con datos del emulador Firestore).

---

## Phase 4: User Story 2 - Persistencia local entre sesiones y cambio de barrio (Priority: P1)

**Goal**: Recordar localmente en el teléfono el barrio elegido entre cierres/reaperturas, bloquear funciones dependientes si no hay barrio seleccionado (FR-002a), permitir cambiar de barrio en ≤3 pasos (FR-005), y manejar con seguridad preferencias corruptas o barrios retirados del catálogo (`YaNoVigente`, FR-005a).

**Independent Test**: Elegir un barrio → cerrar y reabrir app (se mantiene activo sin volver a buscar) → pulsar `"Cambiar barrio"` y elegir otro (persiste tras reinicio) → probar preferencia JSON corrupta (vuelve limpio a selección) → marcar barrio guardado con `activo: false` (muestra `"Barrio ya no vigente"` sin datos anteriores y conserva preferencia hasta elegir uno nuevo).

### Tests for User Story 2

- [X] T031 [P] [US2] Write unit tests for `PreferenciaBarrioSharedPrefs` (read/write JSON on `ecoruta.barrio_activo.v1`, missing key returns `null`, invalid JSON or empty `barrioId` deletes key and returns `null`, zero PII stored) in `test/features/barrios/data/preferencia_barrio_shared_prefs_test.dart`
- [X] T032 [P] [US2] Write unit tests for `BarrioActivoController` transitions (`SinSeleccion`, `Resolviendo`, `Activo`, `YaNoVigente` preserving stored preference without deleting it, replacing on new selection) in `test/features/barrios/application/barrio_activo_controller_test.dart`
- [X] T033 [P] [US2] Write widget tests for `BarrioActivoScreen` and `SeleccionBarrioScreen` covering `"Cambiar barrio"` flow, `"Barrio ya no vigente"` state (hiding prior data and preserving preference), and disabled-features notice / `/` route guard when `SinSeleccion` in `test/features/barrios/presentation/barrio_activo_screen_test.dart`

### Implementation for User Story 2

- [X] T034 [US2] Implement `PreferenciaBarrioSharedPrefs` (`PreferenciaBarrioStore`) persisting `ecoruta.barrio_activo.v1` JSON in `shared_preferences` and safely deleting unreadable/corrupt payloads in `lib/features/barrios/data/preferencia_barrio_shared_prefs.dart`
- [X] T035 [US2] Replace temporary in-memory `PreferenciaBarrioStore` provider with `PreferenciaBarrioSharedPrefs` in `lib/features/barrios/application/providers.dart` and update `BarrioActivoController` to hydrate local preference on startup (`Resolviendo` → `Activo` or `YaNoVigente`, preserving preference on `YaNoVigente`) in `lib/features/barrios/application/barrio_activo_controller.dart`
- [X] T036 [US2] Update root routing in `lib/app.dart` and add disabled-features banner in `lib/features/barrios/presentation/seleccion_barrio_screen.dart` plus defensive `/` route guard in `lib/features/barrios/presentation/barrio_activo_screen.dart` (`"Elige tu barrio para ver esta información."` + `"Elegir barrio"` CTA when `SinSeleccion`, FR-002a)
- [X] T037 [US2] Add always-visible ≥48×48 dp `"Cambiar barrio"` button and `"Barrio ya no vigente"` state (title `"Barrio ya no vigente"`, subtitle with `nombreRespaldo`, hiding stale barrio details, offering `"Elegir otro barrio"`) in `lib/features/barrios/presentation/barrio_activo_screen.dart`

**Checkpoint**: US1 y US2 funcionan juntas de punta a punta con persistencia local real entre sesiones y manejo seguro de cambios o retiros de catálogo.

---

## Phase 5: User Story 3 - Trazabilidad, consulta sin conexión y estados de excepción claros (Priority: P2)

**Goal**: Garantizar comportamiento honesto y accionable ante red lenta (>10 s), modo sin conexión (con y sin caché), errores de servicio, catálogo vacío, búsqueda sin coincidencias (sin inventar ni sugerir barrios vecinos), registros incompletos, no confirmados o vencidos (>90 días).

**Independent Test**: Simular caída/timeout (10 s) de Firestore con y sin caché previa, error de servicio, catálogo vacío, búsqueda `"Barrio Inexistente"`, y barrios con >90 días, `no_confirmado` o sin `fuente`; verificar mensajes exactos en español de Loja, `Semantics(liveRegion: true)`, combinación icono + texto + color, y fecha original conservada en caché.

### Tests for User Story 3

- [X] T038 [P] [US3] Write unit tests for `evaluarFiabilidad(barrio, ahora)` covering priority order (`incompleto` missing `fuente`/`actualizadoEl`/future >1d → `noConfirmado` → `vencido` >90d vs exactly 90d boundary → `vigente`) using injected `Reloj` in `test/features/barrios/domain/fiabilidad_test.dart`
- [X] T039 [P] [US3] Write repository tests for `CatalogoBarriosFirestore` (`Source.server` success within limit, 10s `TimeoutException` fallback to `Source.cache`, `unavailable` fallback to `Source.cache`, `SinConexionSinDatos` when cache empty, `Error` distinguishing timeout vs service, `CatalogoVacio`) in `test/features/barrios/data/catalogo_barrios_firestore_test.dart`
- [X] T040 [P] [US3] Write widget tests for `EstadoPantalla` and exception states in `SeleccionBarrioScreen` and `BarrioActivoScreen` verifying all 6 FR-011 states, `"Datos guardados sin conexión"` + reliability dual badge, `"Limpiar búsqueda"` without neighbor suggestions, `NoVerificable` fallback, and `Semantics(liveRegion: true)` in `test/features/barrios/presentation/estado_pantalla_test.dart`

### Implementation for User Story 3

- [X] T041 [US3] Complete full `evaluarFiabilidad(barrio, ahora)` priority rules (`incompleto`, `noConfirmado`, `vencido` >90 days, `vigente`) in `lib/features/barrios/domain/fiabilidad.dart`
- [X] T042 [US3] Implement `Source.server` with 10s `timeout` → `Source.cache` fallback, `FirebaseException(code: 'unavailable')` vs `TimeoutException` vs service error mapping, and `CatalogoVacio` state in `lib/features/barrios/data/catalogo_barrios_firestore.dart` and `lib/features/barrios/application/catalogo_barrios_controller.dart`
- [X] T043 [US3] Update `BarrioActivoController` to resolve `NoVerificable` state (showing `nombreRespaldo` with `"Reintentar"` and `"Cambiar barrio"`) when catalog fails without cache or returns `CatalogoVacio` (without marking `YaNoVigente`) in `lib/features/barrios/application/barrio_activo_controller.dart`
- [X] T044 [US3] Build reusable `EstadoPantalla` widget with `Semantics(liveRegion: true)`, icon + text + color, and actionable recovery buttons for loading, offline without data, timeout/service error, catalog empty, search without results, and `NoVerificable` in `lib/features/barrios/presentation/widgets/estado_pantalla.dart`
- [X] T045 [US3] Update `IndicadorEstadoDato`, `SeleccionBarrioScreen`, and `BarrioActivoScreen` to pair persistent `"Datos guardados sin conexión"` origin badge with `Fiabilidad` badges (preserving original `actualizadoEl`), integrate `EstadoPantalla` across all exception states, and provide `"Reintentar"` / `"Limpiar búsqueda"` actions in `lib/features/barrios/presentation/widgets/indicador_estado_dato.dart`, `lib/features/barrios/presentation/seleccion_barrio_screen.dart`, and `lib/features/barrios/presentation/barrio_activo_screen.dart`

**Checkpoint**: Las 3 historias de usuario cumplen todos los requisitos `FR-001`–`FR-017` y estados de excepción de la especificación.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Verificación integral de accesibilidad, flujo end-to-end en emulador/dispositivo, higiene de seguridad y ejecución de todas las compuertas constitucionales.

- [X] T046 [P] Add accessibility and large-text widget tests (`textScaler: TextScaler.linear(2.0)`, zero overflow/clipping, ≥48×48 dp hit targets, screen-reader focus order) across both screens in `test/features/barrios/presentation/accesibilidad_test.dart`
- [X] T047 [P] Implement end-to-end integration test covering first-use selection, local persistence after restart, barrio change, offline cache notice, and stale/unconfirmed display against Firestore emulator in `integration_test/seleccion_barrio_flow_test.dart`
- [X] T048 Audit codebase for zero server secrets (`google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`), zero production demo fixtures, and zero PII/location logging in `lib/main.dart` and `firebase/seed/barrios.seed.json`
- [X] T049 Run automated quality gates (`flutter analyze`, `dart format --output=none --set-exit-if-changed .`, `flutter test`, and `firebase emulators:exec --only firestore "cd firebase && npm test"`) and verify manual scenarios 1–13 on Android emulator / iOS simulator per `specs/001-seleccion-barrio-y-base-datos/quickstart.md` *(confirmado por el usuario en ejecución local y en dispositivo)*

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Sin dependencias — inicia de inmediato.
- **Foundational (Phase 2)**: Depende de Phase 1 — **BLOQUEA** todas las historias de usuario (`US1`–`US3`).
- **User Story 1 (Phase 3 — P1 MVP)**: Depende de Phase 2.
- **User Story 2 (Phase 4 — P1)**: Depende de Phase 2 y extiende `BarrioActivoController` / `BarrioActivoScreen` / `app.dart` creados en `US1`.
- **User Story 3 (Phase 5 — P2)**: Depende de Phase 2 y extiende `CatalogoBarriosFirestore`, `fiabilidad.dart` y las pantallas creadas en `US1`–`US2`.
- **Polish (Phase 6)**: Depende de completar `US1`, `US2` y `US3`.

### Within Each User Story

1. Escribir pruebas de la historia (`[P]`) y comprobar que fallen antes de implementar.
2. Lógica de dominio y repositorios de datos antes que controladores.
3. Controladores antes que pantallas.
4. Widgets reutilizables (`[P]`) en paralelo antes de integrarlos en las pantallas.
5. Validar la historia de forma independiente en el checkpoint antes de pasar a la siguiente.

### Parallel Opportunities

- **Phase 1**: `T002`, `T003`, `T004`, `T005` en paralelo tras `T001`.
- **Phase 2**: `T007`–`T016` y `T019` en paralelo (archivos independientes de `core/`, `domain/` y pruebas de mapper/reglas).
- **US1**: Pruebas `T020`–`T021` en paralelo; luego `T022` en paralelo con widgets `T026`–`T028`.
- **US2**: Pruebas `T031`–`T033` en paralelo antes de `T034`–`T037`.
- **US3**: Pruebas `T038`–`T040` en paralelo antes de `T041`–`T045`.
- **Phase 6**: `T046` y `T047` en paralelo antes de la auditoría y compuertas finales `T048`–`T049`.

---

## Parallel Example: User Story 1

```text
# 1. Ejecutar pruebas de US1 en paralelo (deben fallar inicialmente):
T020 [P] [US1] test/features/barrios/domain/buscador_barrios_test.dart
T021 [P] [US1] test/features/barrios/presentation/seleccion_barrio_screen_test.dart

# 2. Construir filtro puro y widgets hoja en paralelo:
T022 [P] [US1] lib/features/barrios/domain/buscador_barrios.dart
T026 [P] [US1] lib/features/barrios/presentation/widgets/indicador_estado_dato.dart
T027 [P] [US1] lib/features/barrios/presentation/widgets/campo_busqueda_barrio.dart
T028 [P] [US1] lib/features/barrios/presentation/widgets/item_barrio.dart
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Completar **Phase 1 (Setup)** + **Phase 2 (Foundational)**.
2. Completar **Phase 3 (US1)**.
3. **DETENERSE Y VALIDAR**: Ejecutar `flutter analyze`, `flutter test` y validar búsqueda + selección + trazabilidad + lector de pantalla con el emulador Firestore antes de avanzar.

### Incremental Delivery

1. Setup + Foundational → base Flutter + Firestore + reglas de seguridad verificadas.
2. Añadir **US1** → MVP de búsqueda y selección manual validado independientemente.
3. Añadir **US2** → persistencia local entre sesiones, cambio de barrio y manejo de `YaNoVigente`.
4. Añadir **US3** → resiliencia offline (caché), límite de 10 s y todos los estados de datos vencidos/no confirmados/incompletos.
5. **Phase 6 (Polish)** → pruebas de accesibilidad (`textScaler` 2.0), integración end-to-end y ejecución completa de compuertas en dispositivo/emulador.

---

## Notes

- Todos los textos de usuario deben mantenerse centralizados en `lib/core/textos/textos_es.dart` siguiendo el contrato [ui-estados.md](./contracts/ui-estados.md).
- Nunca escribir datos semilla de `firebase/seed/barrios.seed.json` en un proyecto Firebase de producción.
- Confirmar cada compuerta de [quickstart.md](./quickstart.md) en emulador Android o simulador iOS antes de dar la especificación `001` por terminada.
