---

description: "Lista de tareas ejecutables para Estado del recorrido del camión recolector y modo de simulación"
---

# Tasks: Estado del recorrido del camión recolector y modo de simulación

**Input**: Documentos de diseño en `/specs/005-estado-recorrido-y-simulacion/`
**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [contracts/](./contracts/), [quickstart.md](./quickstart.md)

**Tests**: Se incluyen tareas explícitas de pruebas unitarias, de *widgets* (accesibilidad `320×640` al `200%` y `Semantics`), de integración y de reglas en emulador local de Firestore porque la Constitución v2.1.0 (`Workflow`) y [spec.md](./spec.md) (`FR-015`, `FR-016`, `SC-001`–`SC-006`) exigen validación integral automatizada y verificación en emulador.

**Organization**: Las tareas se agrupan por historia de usuario (`US1`–`US4`) sobre el proyecto Flutter + Firebase existente (`001`–`004`), con separación estricta en tiempo de compilación entre estado real oficial y simulación demo en memoria.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Puede ejecutarse en paralelo (archivos distintos, sin dependencia de tareas incompletas).
- **[Story]**: Historia de usuario (`[US1]`, `[US2]`, `[US3]`, `[US4]`), únicamente en fases de historias.
- Todas las tareas incluyen rutas exactas de archivos en el repositorio.

## Path Conventions

- Módulo nuevo `lib/features/recorrido/` y pruebas `test/features/recorrido/` sobre la raíz Flutter existente, integrando `lib/core/`, `lib/app.dart`, `lib/features/barrios/`, `firestore.rules`, `firebase/seed/`, `firebase/test/` e `integration_test/`.

---

## Phase 1: Setup (Firestore Security Rules & Local Emulator Seed)

**Purpose**: Habilitar la regla mínima de lectura pública puntual para `/estados_recorrido/{barrioId}`, preparar semillas locales para emulador y asegurar pruebas de reglas desde el inicio.

- [X] T001 Add read-only single-document rule (`allow get: if true; allow list, write: if false;`) for `/estados_recorrido/{barrioId}` in `firestore.rules`
- [X] T002 [P] Create emulator sample dataset (`vigente < 2 h`, `vencido > 2 h`, `no_confirmado`, `incompleto`, `sin_seguimiento_en_vivo`) with `fuente: "Dato de ejemplo (emulador)"` in `firebase/seed/estados_recorrido.seed.json` and update `firebase/seed/cargar_semilla.js` to load `estados_recorrido` (supports relative `actualizadoHaceMinutos` for fresh emulator testing)
- [X] T003 [P] Add `@firebase/rules-unit-testing` cases verifying anonymous `get` succeeds and `list`, `set`, `update`, and `delete` fail on `/estados_recorrido/{barrioId}` in `firebase/test/firestore.rules.test.js` (depends on T001)

---

## Phase 2: Foundational (Core Helpers, Disjoint Domain Models, Reliability & Mapper)

**Purpose**: Utilidad de fecha y hora en Loja (ECT UTC-5), textos en español de Loja, jerarquías de dominio disjuntas en tiempo de compilación (`EstadoRecorridoOficial` frente a `EstadoSimulacionRecorrido`), reglas puras de fiabilidad (2 horas), *fixtures* de prueba y mapper Firestore seguro.

**⚠️ CRITICAL**: Ninguna historia de usuario (`US1`–`US4`) puede comenzar hasta completar esta fase.

- [X] T004 [P] Add `formatearFechaHoraLojaEs` (formatting `d 'de' MMMM 'de' y, HH:mm` using `aHoraLoja`) in `lib/core/fecha/formato_fecha.dart` and add unit tests covering UTC-to-ECT (UTC-5) conversion and midnight boundary in `test/core/formato_fecha_test.dart`
- [X] T005 [P] Add Spanish (Loja) strings for route summary card, `/estado-recorrido` screen, `"Estado real"` / `"Simulación (Demo)"` selector, operational status labels, referential passing-time disclaimer, all 10 real states, persistent `"Simulación · Demo · Dato de ejemplo"` labels, 5 generic demo stages, playback/step buttons, and `Semantics` labels in `lib/core/textos/textos_es.dart`
- [X] T006 [P] Define compile-time official domain types (`EstadoOperativoRecorrido`, `EstimacionPasoCamion`, `EstadoRecorridoOficial`) in `lib/features/recorrido/domain/estado_recorrido_oficial.dart`, `PublicacionRecorridoVerificada` + sealed `EstadoConsultaRecorrido` (`MotivoSinBarrioRecorrido`) in `lib/features/recorrido/domain/consulta_estado_recorrido.dart`, and `RecorridoOficialRepository` interface in `lib/features/recorrido/domain/recorrido_oficial_repository.dart`
- [X] T007 [P] Implement pure `evaluarFiabilidadRecorrido` (`umbralVigenciaRecorrido = Duration(hours: 2)`, earlier `validoHasta` override, `toleranciaFechaFuturaRecorrido = Duration(minutes: 15)`, and 4 required Q3 fields) in `lib/features/recorrido/domain/fiabilidad_recorrido.dart` (depends on T006)
- [X] T008 [P] Define strictly isolated simulation domain types (`EstadoReproduccionSimulacion`, `EtapaSimulacionRecorrido`, `EstadoSimulacionRecorrido`) with zero imports from Firestore or `001`–`004` in `lib/features/recorrido/domain/simulacion_recorrido.dart`
- [X] T009 [P] Create shared deterministic test fixtures (`recorrido_fixture.dart`) for official route states (`vigente`, `vencido`, `validoHasta` expired, `noConfirmado`, `incompleto`, `sinSeguimientoEnVivo`) and `LectorRecorridoFirestore` fake builders in `test/fixtures/recorrido_fixture.dart` (depends on T006)
- [X] T010 Write unit tests for `evaluarFiabilidadRecorrido` (exact 2 h boundary, `validoHasta` precedence, >15 min future date, each of 4 missing required fields, optional missing fields) in `test/features/recorrido/domain/fiabilidad_recorrido_test.dart` and for `RecorridoFirestoreMapper` in `test/features/recorrido/data/recorrido_firestore_mapper_test.dart` (depends on T007, T009)
- [X] T011 Implement strictly typed `RecorridoFirestoreMapper` (safe `Timestamp`/`DateTime`/`String` parsing, optional `tramoActual`/`nombreFunda`, discarding malformed/inverted `EstimacionPasoCamion` without invalidating confirmed reports) in `lib/features/recorrido/data/recorrido_firestore_mapper.dart` (depends on T006, T010)

**Checkpoint**: Fundación lista — reglas de acceso, formatos ECT, textos, modelos tipados disjuntos, fiabilidad de 2 h, mapper y *fixtures* validados.

---

## Phase 3: User Story 1 - Consulta oficial del estado del recorrido del camión recolector para el barrio activo (Priority: P1) 🎯 MVP

**Goal**: Permitir que una persona en Loja con barrio activo (`001`) abra `"Estado del recorrido"` desde la tarjeta resumen en `"Tu barrio en Loja"` (en la vista `"Estado real"` por defecto) y consulte la publicación municipal oficial vigente con estado operativo, tramo opcional, turno/funda correlacionados (`002`), estimación referencial explícita, fuente oficial y fecha/hora de actualización en ECT, sin cuenta ni permiso GPS.

**Independent Test**: Con un barrio activo confirmado y publicación oficial vigente `< 2 h`, abrir `"Tu barrio en Loja"`, verificar `TarjetaResumenEstadoRecorrido`, navegar a `/estado-recorrido`, validar el modo `"Estado real"` por defecto, la presentación multimodal de estado/funda (`icono + texto + color`), la nota referencial en estimaciones, la fuente y hora ECT, y cero solicitudes de cuenta o GPS.

### Tests for User Story 1

> **NOTE: Escribir primero estas pruebas y verificar que fallen antes de completar la implementación**

- [X] T012 [P] [US1] Write repository unit tests covering `Source.server` valid lookup by `barrioId`, `OrigenDato.servidor`, optional estimation/bag fields, and `isFromCache` provenance in `test/features/recorrido/data/recorrido_oficial_firestore_test.dart`
- [X] T013 [P] [US1] Write controller unit tests covering `RecorridoOficialController` reactive loading for `BarrioActivo`, attaching optional `HorarioConsultado` (`002`) without blocking, and `reintentar()` in `test/features/recorrido/application/recorrido_oficial_controller_test.dart`
- [X] T014 [P] [US1] Write widget tests for `TarjetaResumenEstadoRecorrido` in `test/features/recorrido/presentation/tarjeta_resumen_estado_recorrido_test.dart` and `EstadoRecorridoScreen` (default `"Estado real"` view, confirmed live route status, `EstimacionPasoCamion` referential disclaimer, `BadgeFunda`, `fuente`, and ECT date/time) in `test/features/recorrido/presentation/estado_recorrido_screen_test.dart`

### Implementation for User Story 1

- [X] T015 [US1] Implement `RecorridoOficialFirestore` querying `/estados_recorrido/{barrioId}` (`Source.server` with 10 s timeout and injectable `LectorRecorridoFirestore`) in `lib/features/recorrido/data/recorrido_oficial_firestore.dart` and register official repository/controller Riverpod providers in `lib/features/recorrido/application/providers.dart` (depends on T011, T012)
- [X] T016 [US1] Implement `RecorridoOficialController` (`AsyncNotifier<EstadoConsultaRecorrido>`) watching `barrioActivoControllerProvider` and reading optional `horarioBarrioControllerProvider` context in `lib/features/recorrido/application/recorrido_oficial_controller.dart` (depends on T013, T015)
- [X] T017 [P] [US1] Build compact `TarjetaResumenEstadoRecorrido` (rendering real status summary only and `>= 48×48 dp` navigation action) in `lib/features/recorrido/presentation/widgets/tarjeta_resumen_estado_recorrido.dart` and base `VistaEstadoRealRecorrido` (confirmed live route card with `IndicadorEstadoDato`, optional `tramoActual`, `EstimacionPasoCamion` referential disclaimer, `BadgeFunda`, `fuente`, ECT timestamp, and `"Reintentar"`) in `lib/features/recorrido/presentation/widgets/vista_estado_real_recorrido.dart` (depends on T004, T005, T016)
- [X] T018 [US1] Build `EstadoRecorridoScreen` with top two-mode selector (`"Estado real"` default vs `"Simulación (Demo)"`) in `lib/features/recorrido/presentation/estado_recorrido_screen.dart`, register `EcoRutaApp.rutaEstadoRecorrido = '/estado-recorrido'` in `lib/app.dart`, and integrate `TarjetaResumenEstadoRecorrido` in `lib/features/barrios/presentation/barrio_activo_screen.dart` (depends on T014, T017)

**Checkpoint**: US1 es completamente funcional y verificable de forma independiente (consulta oficial del estado del recorrido del barrio activo desde `"Tu barrio en Loja"`).

---

## Phase 4: User Story 2 - Transparencia total ante ausencia de seguimiento en vivo, caché sin conexión y datos vencidos o no confirmados (Priority: P1)

**Goal**: Comunicar con total honestidad todos los estados de procedencia y excepción en la vista `"Estado real"` (`cargando`, `caché offline` conservando fecha original, `sin conexión sin caché`, `vencido > 2 h`, `incompleto`, `pendiente de confirmación municipal`, `sin barrio activo` / no vigente / no verificable, `sin seguimiento en tiempo real publicado` apoyado en `002`, y `error / timeout <= 10 s`), ofreciendo acciones útiles y acceso desde `"Elige tu barrio"` cuando aún no hay barrio activo, sin inventar ni simular posiciones como reales.

**Independent Test**: Probar independientemente las 10 condiciones de `FR-006` y verificar indicadores multimodales (`icono + texto + color`), preservación de `fuente` y `actualizadoEl` originales en caché/vencidos, cero coordenadas/posiciones inventadas, acceso desde `"Elige tu barrio"` sin barrio activo y enlace directo a `"Simulación (Demo)"`.

### Tests for User Story 2

- [X] T019 [P] [US2] Expand `test/features/recorrido/data/recorrido_oficial_firestore_test.dart` to test `!exists`/`!activo` -> `RecorridoSinSeguimientoPublicado`, `sinSeguimientoEnVivo` preserving `origenPublicacion`/`fiabilidadPublicacion`/`fuentePublicacion`/`actualizadoElPublicacion` (even when `cache`/`vencido`/`noConfirmado`/`incompleto`), 10 s timeout -> cache vs `RecorridoError(tiempoAgotado)`, `unavailable` -> cache (`OrigenDato.cache`) vs `RecorridoSinConexionSinDatos`, cached + expired (`> 2 h`), `incompleto`, and `noConfirmado`
- [X] T020 [P] [US2] Expand `test/features/recorrido/application/recorrido_oficial_controller_test.dart` to test `BarrioResolviendo` -> `RecorridoCargando`, `BarrioSinSeleccion`, `BarrioYaNoVigente`, `BarrioNoVerificable`, and propagation of all provenance/error states
- [X] T021 [P] [US2] Expand `test/features/recorrido/presentation/estado_recorrido_screen_test.dart` and `test/features/recorrido/presentation/tarjeta_resumen_estado_recorrido_test.dart` to assert all 10 real states (multimodal `icono + texto + color`, combined cache + expired warning with original timestamp, zero invented positions, `"Elegir barrio"` / `"Reintentar"` / `"Abrir Simulación (Demo)"` actions), honest handling when `002` `horarioApoyo` is `noConfirmado`/`incompleto`/`HorarioSinPublicar` (never showing unconfirmed bag/schedule as confirmed), and entry from `SeleccionBarrioScreen`

### Implementation for User Story 2

- [X] T022 [US2] Complete offline cache fallback (`_intentarCache`), timeout/unavailable classification, and `sinSeguimientoEnVivo` precedence (preserving `origenPublicacion`, `fiabilidadPublicacion`, and metadata) in `lib/features/recorrido/data/recorrido_oficial_firestore.dart`, and handle `BarrioResolviendo` -> `RecorridoCargando`, `BarrioSinSeleccion`, `BarrioYaNoVigente`, and `BarrioNoVerificable` in `lib/features/recorrido/application/recorrido_oficial_controller.dart` (depends on T019, T020)
- [X] T023 [US2] Complete all 10 real-status exception states in `lib/features/recorrido/presentation/widgets/vista_estado_real_recorrido.dart` and `lib/features/recorrido/presentation/widgets/tarjeta_resumen_estado_recorrido.dart` (preserving provenance warnings on `sinSeguimientoEnVivo` when backed by a doc, displaying `002` reference safely without presenting `noConfirmado`/`incompleto` shifts as confirmed, and providing direct callback to switch to `"Simulación (Demo)"`), and add secondary entry button to `/estado-recorrido` in `lib/features/barrios/presentation/seleccion_barrio_screen.dart` when `sinBarrioActivo` (depends on T021, T022)

**Checkpoint**: US1 y US2 funcionan juntas de forma honesta y resiliente en todos los escenarios reales, sin conexión y sin seguimiento publicado.

---

## Phase 5: User Story 3 - Modo explícito de demostración / simulación interactiva paso a paso bajo aislamiento estricto (Priority: P1)

**Goal**: Ofrecer en el selector `"Simulación (Demo)"` un recorrido demostrativo genérico e independiente del barrio real de 5 etapas (avance automático cada 3 s + paso manual), con etiqueta visible y persistente `"Simulación · Demo · Dato de ejemplo"` (`icono + texto + color`), controles para iniciar, pausar, reanudar, avanzar/retroceder por pasos y reiniciar limpiamente en cualquier momento, y aislamiento total respecto a Firestore y a `001`–`004`.

**Independent Test**: Abrir `"Simulación (Demo)"` tanto con barrio activo como sin barrio activo y sin conexión; verificar etiqueta persistente `"Simulación · Demo · Dato de ejemplo"` y nota de no-GPS/no-notificación SO; ejecutar `Iniciar`, observar progreso paso a paso, `Pausar`, `Reanudar`, avance/retroceso manual y `Reiniciar` a mitad y al final; comprobar que `001`–`004` y Firestore no reciben escrituras ni alteraciones y al volver a `"Estado real"` se muestra intacta la condición verificable real.

### Tests for User Story 3

- [X] T024 [P] [US3] Write unit tests for pure simulation state invariants in `test/features/recorrido/domain/simulacion_recorrido_test.dart` and deterministic `SimulacionRecorridoController` transitions (`listo` -> `enCurso` 3 s ticks -> `pausado` -> `reanudar` -> `completado` -> `reiniciar`, manual `avanzarPaso`/`retrocederPaso`, rapid repeated taps, `dispose` timer cleanup, and zero calls to Firestore/SharedPreferences/notifications) in `test/features/recorrido/application/simulacion_recorrido_controller_test.dart`
- [X] T025 [P] [US3] Expand `test/features/recorrido/presentation/estado_recorrido_screen_test.dart` to test `"Simulación (Demo)"` mode: persistent `"Simulación · Demo · Dato de ejemplo"` banner, non-GPS/non-OS-notification disclaimer, `Iniciar`/`Pausar`/`Reanudar`/`Reiniciar`/manual step buttons, offline & no-barrio operation, and unchanged real status + `001`/`002`/`004` state upon switching back to `"Estado real"`

### Implementation for User Story 3

- [X] T026 [P] [US3] Implement `FuenteSimulacionDemo` providing 5 fixed generic illustrative stages over `"Sector de ejemplo — Loja (Dato ficticio)"` completely independent of `001` and `002` in `lib/features/recorrido/data/fuente_simulacion_demo.dart` (depends on T008)
- [X] T027 [US3] Implement `SimulacionRecorridoController` with injectable `TimerFactory` (default 3 s periodic step), sequential guard against rapid taps, clean `reiniciar()`/`dispose()` timer cancellation, and zero real-data dependencies in `lib/features/recorrido/application/simulacion_recorrido_controller.dart`, and expose its isolated provider in `lib/features/recorrido/application/providers.dart` (depends on T024, T026)
- [X] T028 [US3] Implement `VistaSimulacionDemo` with immovable top persistent `"Simulación · Demo · Dato de ejemplo"` banner (`icono + texto + color`), step progress indicator (`Paso X de 5`), illustrative `BadgeFunda`, non-OS visual step message, and `Iniciar`/`Pausar`/`Reanudar`/`Reiniciar`/`Paso anterior`/`Siguiente paso` controls in `lib/features/recorrido/presentation/widgets/vista_simulacion_demo.dart` and wire mode switching in `lib/features/recorrido/presentation/estado_recorrido_screen.dart` (depends on T025, T027)

**Checkpoint**: US3 es completamente funcional y verificable de forma independiente bajo aislamiento estricto.

---

## Phase 6: User Story 4 - Cambio limpio de barrio, accesibilidad móvil y seguridad de acceso (Priority: P2)

**Goal**: Garantizar actualización limpia e inmediata al cambiar manualmente de barrio (`001`) sin arrastrar datos del barrio previo, accesibilidad móvil completa (`SafeArea`, controles `>= 48×48 dp`, `320×640` con texto al `200%` sin desbordes ni recortes, `Semantics` y `liveRegion` ordenados) y validación integral de extremo a extremo.

**Independent Test**: Cambiar del Barrio A (con estado publicado) al Barrio B (sin seguimiento publicado) y comprobar limpieza inmediata del estado previo; validar toda la pantalla (vista real y demo) a `320×640` con `textScaler: 2.0` y `Semantics`/`liveRegion`; ejecutar el flujo E2E en `integration_test/`.

### Tests for User Story 4

- [X] T029 [P] [US4] Add controller race-condition test verifying Barrio A -> Barrio B switch cancels/ignores stale in-flight Barrio A results via `_solicitudActiva` ticket in `test/features/recorrido/application/recorrido_oficial_controller_test.dart`
- [X] T030 [P] [US4] Write accessibility widget tests verifying `320×640` layout at `textScaler: 2.0` without `RenderFlex overflow`, `>= 48×48 dp` minimum hit targets across all mode/real/demo controls, `SafeArea`, multimodal icon + text + color, and `Semantics` / `liveRegion` nodes in `test/features/recorrido/presentation/accesibilidad_recorrido_test.dart`
- [X] T031 [US4] Refine responsive wrapping, `ConstrainedBox(minHeight: 48)`, `SafeArea`, and concise `liveRegion` summary semantics in `lib/features/recorrido/presentation/estado_recorrido_screen.dart`, `lib/features/recorrido/presentation/widgets/vista_estado_real_recorrido.dart`, `lib/features/recorrido/presentation/widgets/vista_simulacion_demo.dart`, and `lib/features/recorrido/presentation/widgets/tarjeta_resumen_estado_recorrido.dart` (depends on T029, T030)
- [X] T032 [US4] Write end-to-end integration test covering real route status lookup, absence of live tracking, neighborhood change isolation (`001`/`002`), and interactive simulation lifecycle without mutating `001`–`004` or writing to Firestore in `integration_test/estado_recorrido_flow_test.dart` (depends on T031)

**Checkpoint**: US4 verificada — cambio limpio de barrio, accesibilidad móvil al 200 % en `320×640` y flujo integral validado.

---

## Phase 7: Polish & Cross-Cutting Verification

**Purpose**: Confirmar cumplimiento estricto de fronteras de compilación, análisis estático, formato, pruebas completas de Flutter y validación de reglas en Firebase Local Emulator Suite.

- [X] T033 [P] Audit imports and docstrings in `lib/features/recorrido/` verifying zero imports of `cloud_firestore`, `barrios`, `horarios`, `guia_residuos`, or `recordatorios` inside `simulacion_recorrido.dart`, `fuente_simulacion_demo.dart`, `simulacion_recorrido_controller.dart`, and `vista_simulacion_demo.dart`
- [X] T034 Run `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, and full `flutter test` suite verifying all `001`–`005` unit, widget, and accessibility tests pass without warnings or skips
- [X] T035 Run Firebase Local Emulator rules validation (`firebase emulators:start --only firestore` + `Push-Location firebase; npm test; Pop-Location`) and seed check per `specs/005-estado-recorrido-y-simulacion/quickstart.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: Sin dependencias — puede iniciar de inmediato (`T001` bloquea a `T003`; `T002` es paralela).
- **Phase 2 (Foundational)**: Sin dependencia obligatoria de Phase 1 para código Dart puro (`T004`–`T009` en paralelo) — **BLOQUEA** todas las historias de usuario (`US1`–`US4`).
- **Phase 3 (US1 - P1 MVP)**: Depende de Phase 2 (`T004`–`T011`). Entrega la consulta real oficial desde `"Tu barrio en Loja"`.
- **Phase 4 (US2 - P1)**: Depende de US1 (`T015`–`T018` como base del repositorio, controlador y vistas reales) para completar los 10 estados de excepción y acceso desde `SeleccionBarrioScreen`.
- **Phase 5 (US3 - P1)**: Depende únicamente de Phase 2 (`T005`, `T008`) y de la pantalla contenedor `EstadoRecorridoScreen` (`T018`) para el selector de modo — su lógica pura y controlador (`T024`, `T026`, `T027`) pueden desarrollarse en paralelo con US1/US2.
- **Phase 6 (US4 - P2)**: Depende de US1, US2 y US3 completos para auditar cambio de barrio, accesibilidad `320×640` al `200%` y flujo E2E.
- **Phase 7 (Polish)**: Depende de Phases 1–6 completas.

### Parallel Opportunities

- **Phase 1**: `T002` en paralelo con `T001` / `T003`.
- **Phase 2**: `T004`, `T005`, `T006`, `T008` en paralelo; luego `T007` y `T009` en paralelo; luego `T010` → `T011`.
- **Phase 3 (US1)**: `T012`, `T013`, `T014` en paralelo (tests primero); `T017` puede avanzar en paralelo con los últimos ajustes una vez que la firma de `T016` esté definida.
- **Phase 4 (US2)**: `T019`, `T020`, `T021` en paralelo (tests primero).
- **Phase 5 (US3)**: `T024`, `T025`, `T026` en paralelo (su rama de dominio/datos no comparte archivos con US1/US2).
- **Phase 6 (US4)**: `T029` y `T030` en paralelo antes de `T031` → `T032`.

---

## Parallel Example: User Story 1 & User Story 3

```text
# Tests iniciales en paralelo (US1):
T012: test/features/recorrido/data/recorrido_oficial_firestore_test.dart
T013: test/features/recorrido/application/recorrido_oficial_controller_test.dart
T014: test/features/recorrido/presentation/tarjeta_resumen_estado_recorrido_test.dart + estado_recorrido_screen_test.dart

# Implementación paralela entre ramas aisladas (US1 vs US3 tras T008):
T015..T017 (rama oficial: recorrido_oficial_firestore.dart, controller, vista_estado_real_recorrido.dart)
T026..T027 (rama demo aislada: fuente_simulacion_demo.dart, simulacion_recorrido_controller.dart)
```

---

## Implementation Strategy

### MVP First (User Story 1 + Setup)

1. Completar **Phase 1 (Setup)** (`firestore.rules`, semilla y pruebas de reglas) y **Phase 2 (Foundational)** (`formato_fecha.dart`, `textos_es.dart`, jerarquías disjuntas en `domain/`, `fiabilidad_recorrido.dart`, mapper y fixtures).
2. Completar **Phase 3 (US1)** y validar independientemente consulta confirmada real desde `"Tu barrio en Loja"`.

### Incremental Delivery

1. Añadir **Phase 4 (US2)** para cubrir honestamente ausencia real de seguimiento en vivo, caché offline, vencimiento > 2 h, incompleto, no confirmado, sin barrio activo y errores/timeout.
2. Añadir **Phase 5 (US3)** para habilitar el modo interactivo `"Simulación (Demo)"` paso a paso bajo aislamiento estricto.
3. Añadir **Phase 6 (US4)** y **Phase 7 (Polish)** para validar cambio de barrio, accesibilidad `320×640` al `200%`, `integration_test`, `flutter analyze`, `dart format`, `flutter test` y emulador Firebase.

---

## Notes

- Toda tarea con `[P]` modifica archivos independientes sin dependencias sin completar.
- Quedan estrictamente fuera de alcance `Firebase Auth`, `Cloud Functions`, recolección GPS del usuario en segundo plano y afirmaciones de cobertura GPS municipal real sin respaldo oficial (`FR-017`).
- Verificar que las pruebas de US1, US2, US3 y US4 fallen antes de escribir su implementación correspondiente (TDD).
