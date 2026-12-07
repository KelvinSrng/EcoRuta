---

description: "Lista de tareas ejecutables para Consulta de horarios y tipo de funda por barrio"
---

# Tasks: Consulta de horarios y tipo de funda por barrio

**Input**: Documentos de diseño en `/specs/002-horarios-y-funda-por-barrio/`
**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [contracts/](./contracts/), [quickstart.md](./quickstart.md)

**Tests**: Se incluyen tareas de pruebas unitarias, de *widgets*, de integración y de reglas de seguridad porque la Constitución v2.1.0 exige `flutter test` y validación de `firestore.rules` con Firebase Local Emulator Suite como compuertas obligatorias.

**Organization**: Las tareas se agrupan por historia de usuario (`US1`, `US2`, `US3`) sobre el proyecto Flutter + Firebase ya inicializado en `001`.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Puede ejecutarse en paralelo (archivos distintos, sin dependencia de tareas incompletas).
- **[Story]**: Historia de usuario (`[US1]`, `[US2]`, `[US3]`), únicamente en fases de historias.
- Todas las tareas incluyen rutas exactas de archivos en el repositorio.

## Path Conventions

- Módulo nuevo `lib/features/horarios/` y pruebas `test/features/horarios/` sobre la raíz Flutter existente, reutilizando `lib/core/` y `lib/features/barrios/` de `001`.

---

## Phase 1: Setup (Infrastructure & Security Rules)

**Purpose**: Extender las reglas de seguridad, datos semilla de emulador y pruebas de reglas para `/horarios_barrio/{barrioId}`.

- [X] T001 [P] Add least-privilege read-only `get` rule (denying `list` and client `write`) for `/horarios_barrio/{barrioId}` in `firestore.rules`
- [X] T002 [P] Create emulator-only schedule seed data marked with `fuente: "Dato de ejemplo (emulador)"` (`san-sebastian` valid differentiated shifts, `jipiro` >30-day stale, `motupe-sector-norte` `no_confirmado`, `daniel-alvarez` partial missing hour/bag, and `la-pradera` omitted without schedule) in `firebase/seed/horarios.seed.json` and extend `firebase/seed/cargar_semilla.js` to seed `horarios_barrio`
- [X] T003 Extend security rules tests (`get` allowed, `list` denied, and client writes denied on `/horarios_barrio/{barrioId}`) in `firebase/test/firestore.rules.test.js` (depends on T001)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Textos en español, helpers de hora oficial de Loja (`UTC-5`), entidades de dominio y mapeador Firestore con pruebas previas.

**⚠️ CRITICAL**: Ninguna historia de usuario (`US1`–`US3`) puede comenzar hasta completar esta fase.

- [X] T004 [P] Add Spanish schedule, bag, referential-estimate, weekday, and exception-state strings in `lib/core/textos/textos_es.dart` and ECT (`UTC-5`) weekday/time formatting helpers in `lib/core/fecha/formato_fecha.dart`
- [X] T005 [P] Define immutable `HoraMinuto` value object (`HH:mm` parser, validation, minute comparison) in `lib/features/horarios/domain/hora_minuto.dart`
- [X] T006 [P] Define `TurnoRecoleccion` in `lib/features/horarios/domain/turno_recoleccion.dart` and `HorarioBarrio` in `lib/features/horarios/domain/horario_barrio.dart` (depends on T005)
- [X] T007 [P] Define `HorarioConsultado` in `lib/features/horarios/domain/horario_consultado.dart`, sealed `EstadoHorarioBarrio` in `lib/features/horarios/domain/estado_horario_barrio.dart`, and `HorarioBarriosRepository` contract in `lib/features/horarios/domain/horario_barrios_repository.dart` (depends on T006)
- [X] T008 [P] Create shared schedule fixtures (`Dato de ejemplo` labeled) in `test/fixtures/horarios_fixture.dart` and write unit tests for `HorarioFirestoreMapper` (valid document, invalid `diaSemana` discarded, `horaFin < horaInicio` discarding invalid hours, optional bag/note, unknown confirmation state as `noConfirmado`, `activo: false`) in `test/features/horarios/data/horario_firestore_mapper_test.dart`
- [X] T009 Implement `HorarioFirestoreMapper` parsing `/horarios_barrio/{barrioId}` and `turnos[]` strictly without dynamic calls in `lib/features/horarios/data/horario_firestore_mapper.dart` (depends on T005, T006, T008)
- [X] T010 [P] Define `evaluarFiabilidadHorario` skeleton in `lib/features/horarios/domain/fiabilidad_horario.dart` and `TurnoConEstado` / `ProximaRecoleccion` models in `lib/features/horarios/domain/proxima_recoleccion.dart` (depends on T006)

**Checkpoint**: Fundación lista — reglas de `horarios_barrio`, entidades y mapper validados; pueden iniciar las historias de usuario.

---

## Phase 3: User Story 1 - Consulta inmediata de próxima recolección y funda correspondiente (Priority: P1) 🎯 MVP

**Goal**: Mostrar directamente en `BarrioActivoScreen` la próxima recolección del barrio activo (`Hoy`, `Mañana` o próximo día), la funda con icono + nombre oficial + color accesible, la ventana horaria etiquetada explícitamente como estimación referencial y la trazabilidad oficial.

**Independent Test**: Con un barrio activo con horario confirmado, abrir `BarrioActivoScreen` y comprobar en ≤15 s el resumen de `"Próxima recolección"`, funda con icono + texto + color, `"Horario estimado: ..."`, nota referencial de variabilidad, fuente oficial y fecha de actualización navegables con lector de pantalla.

### Tests for User Story 1

> **NOTE: Escribir primero estas pruebas y verificar que fallen antes de completar la implementación**

- [X] T011 [P] [US1] Write unit tests for `calcularProximaRecoleccion` covering Loja `UTC-5` time, `"Hoy"` before `horaFin`, `"Hoy"` all day when no hour published, advancing to `"Mañana"`/`"Próximo {día}"` when today's `horaFin` passed (`concluidoHoy = true`), multiple shifts in one day, and `<5 ms` calculation benchmark in `test/features/horarios/domain/proxima_recoleccion_test.dart`
- [X] T012 [P] [US1] Write widget tests for `BadgeFunda` verifying icon + official text + accessible color for `verde`, `azul`, `negra`, `blanca`/`gris`, unknown neutral fallback, and missing bag placeholder (`"Funda pendiente de confirmación"`) in `test/features/horarios/presentation/badge_funda_test.dart`
- [X] T013 [P] [US1] Write widget tests for `TarjetaProximaRecoleccion` and `SeccionHorariosBarrio` inside `BarrioActivoScreen` verifying next collection card, estimated window + referential note (FR-005), official `fuente` and `actualizadoEl`, and `Semantics` labels in `test/features/horarios/presentation/seccion_horarios_barrio_test.dart`

### Implementation for User Story 1

- [X] T014 [P] [US1] Implement pure `calcularProximaRecoleccion` and chronological weekly shift sorting in Loja time (`UTC-5`) in `lib/features/horarios/domain/proxima_recoleccion.dart`
- [X] T015 [P] [US1] Implement pure `resolverVisualFunda` mapping `claveColorFunda` to Material icon and WCAG ≥4.5:1 colors (with neutral fallback) in `lib/features/horarios/presentation/widgets/visual_funda.dart`
- [X] T016 [P] [US1] Build accessible `BadgeFunda` widget combining icon, official bag name, support color, and `Semantics` in `lib/features/horarios/presentation/widgets/badge_funda.dart` (depends on T015)
- [X] T017 [US1] Implement base `HorarioBarriosFirestore` reading `/horarios_barrio/{barrioId}` (`activo == true`, `isFromCache` mapping) in `lib/features/horarios/data/horario_barrios_firestore.dart` and wire `horarioBarriosRepositoryProvider` in `lib/features/horarios/application/providers.dart`
- [X] T018 [US1] Implement initial `HorarioBarrioController` (`AsyncNotifier`) watching `barrioActivoControllerProvider` and deriving `ProximaRecoleccion` in `lib/features/horarios/application/horario_barrio_controller.dart` (depends on T014, T017)
- [X] T019 [US1] Build `TarjetaProximaRecoleccion` widget displaying `"Próxima recolección"`, day badge, `BadgeFunda`, `"Horario estimado: ..."` and referential disclaimer note in `lib/features/horarios/presentation/widgets/tarjeta_proxima_recoleccion.dart` (depends on T016)
- [X] T020 [US1] Build initial `SeccionHorariosBarrio` (displaying `TarjetaProximaRecoleccion`, schedule `Fuente:` + `Actualizado el ...` and base `IndicadorEstadoDato` per FR-006) and embed it directly inside `BarrioActivoScreen` above `"Cambiar barrio"` when state is `BarrioActivo`, adding `horarioBarriosRepositoryProvider` test overrides to `001` widget tests (`test/widget_test.dart`, `test/features/barrios/presentation/`) so all `001` tests stay green in `lib/features/horarios/presentation/widgets/seccion_horarios_barrio.dart` and `lib/features/barrios/presentation/barrio_activo_screen.dart` (depends on T018, T019)

**Checkpoint**: US1 es completamente funcional y verificable de forma independiente (MVP de consulta directa de próxima recolección y funda).

---

## Phase 4: User Story 2 - Calendario semanal completo y cambio limpio entre barrios (Priority: P1)

**Goal**: Mostrar todos los turnos semanales ordenados con sus fundas diferenciadas y garantizar que al cambiar de barrio se actualice o limpie de inmediato sin arrastrar ni extrapolar horarios del barrio anterior.

**Independent Test**: Consultar un barrio con varios turnos y fundas en la semana; luego cambiar a otro barrio con distinto horario y a otro sin calendario, verificando actualización inmediata y cero mezcla de datos previos.

### Tests for User Story 2

- [X] T021 [P] [US2] Write unit tests for `HorarioBarrioController` verifying immediate reload on `barrioId` change, ignoring stale completions from prior barrio, `HorarioSinPublicar` for barrios without schedule, and clearing when active barrio becomes `BarrioYaNoVigente` / `BarrioSinSeleccion` in `test/features/horarios/application/horario_barrio_controller_test.dart`
- [X] T022 [P] [US2] Expand widget tests in `test/features/horarios/presentation/seccion_horarios_barrio_test.dart` covering multi-shift weekly schedule list, `"Ventana estimada concluida hoy"`, and switching from Barrio A (scheduled) to Barrio B (different or unpublished schedule)

### Implementation for User Story 2

- [X] T023 [US2] Build `ListaTurnosSemanales` widget rendering sorted weekly shifts, differentiated `BadgeFunda` per shift, optional operational notes, and `"Ventana estimada concluida hoy"` indicator in `lib/features/horarios/presentation/widgets/lista_turnos_semanales.dart` (depends on T016)
- [X] T024 [US2] Harden `HorarioBarrioController` to guard against out-of-order async responses when switching barrios quickly and reset cleanly outside `BarrioActivo` in `lib/features/horarios/application/horario_barrio_controller.dart`
- [X] T025 [US2] Integrate `ListaTurnosSemanales` and `HorarioSinPublicar` state (`"Este barrio aún no tiene calendario de recolección publicado."` with `"Reintentar"` and `"Cambiar barrio"`) into `lib/features/horarios/presentation/widgets/seccion_horarios_barrio.dart`

**Checkpoint**: US1 y US2 funcionan juntas con calendario semanal completo y cambio limpio entre barrios.

---

## Phase 5: User Story 3 - Trazabilidad sin conexión, datos vencidos, incompletos o faltantes (Priority: P2)

**Goal**: Comunicar con honestidad caché sin conexión (preservando fecha original), corte a los 10 s ante fallos de red, calendarios vencidos (>30 días), datos no confirmados y turnos parciales sin inventar ni extrapolar valores.

**Independent Test**: Probar modo sin conexión con y sin caché, timeout de 10 s, error de servicio, calendario >30 días, estado `no_confirmado` y turnos sin hora o sin funda; verificar advertencias (icono + texto + color), `Semantics(liveRegion: true)` y botón `"Reintentar"`.

### Tests for User Story 3

- [X] T026 [P] [US3] Write unit tests for `evaluarFiabilidadHorario` covering priority rules (`incompleto` missing `fuente`/`actualizadoEl`/future >1d/empty turns/missing bag or hours → `noConfirmado` → `vencido` >30d vs exact 30d boundary → `vigente`) using injected `Reloj` in `test/features/horarios/domain/fiabilidad_horario_test.dart`
- [X] T027 [P] [US3] Write repository tests for `HorarioBarriosFirestore` covering `Source.server` success, `HorarioSinPublicar` when server returns `!exists` or `activo: false` (without cache fallback), 10s `TimeoutException` fallback to `Source.cache`, `unavailable` fallback to `Source.cache`, `HorarioSinConexionSinDatos`, and `HorarioError` (`tiempoAgotado` vs `servicio`) in `test/features/horarios/data/horario_barrios_firestore_test.dart`
- [X] T028 [P] [US3] Expand widget tests in `test/features/horarios/presentation/seccion_horarios_barrio_test.dart` covering all 6 FR-012 states (`HorarioCargando`, `HorarioError`, `OrigenDato.cache` keeping original date + `"Reintentar"`, `HorarioSinConexionSinDatos`, partial turns showing `"Horario estimado no disponible"` / `"Funda pendiente de confirmación"`, and `vencido` >30d / `noConfirmado`) plus `Semantics(liveRegion: true)`

### Implementation for User Story 3

- [X] T029 [US3] Complete full `evaluarFiabilidadHorario(horario, ahoraUtc)` rules (30-day threshold and partial-turn checks) in `lib/features/horarios/domain/fiabilidad_horario.dart`
- [X] T030 [US3] Implement `Source.server` with 10s `timeout` → `Source.cache` fallback (treating authoritative server `!exists`/`!activo` as `HorarioSinPublicar`), `unavailable` vs `TimeoutException` vs `servicio` distinction in `lib/features/horarios/data/horario_barrios_firestore.dart`
- [X] T031 [US3] Integrate reused `IndicadorEstadoDato` (`origen` + `fiabilidad` keeping original `actualizadoEl`), `"Reintentar"` recovery actions, and explicit partial-field labels (`"Horario estimado no disponible"`, `"Funda pendiente de confirmación"`) across `lib/features/horarios/presentation/widgets/tarjeta_proxima_recoleccion.dart`, `lib/features/horarios/presentation/widgets/lista_turnos_semanales.dart`, and `lib/features/horarios/presentation/widgets/seccion_horarios_barrio.dart`

**Checkpoint**: Las 3 historias cumplen todos los requisitos `FR-001`–`FR-017` y estados de excepción de `002`.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Accesibilidad integral, flujo end-to-end contra emulador, compatibilidad con `001` y ejecución de todas las compuertas constitucionales.

- [X] T032 [P] Add accessibility and large-text widget tests (`textScaler: 2.0`, zero overflow on 320×640 viewport, ≥48 dp touch targets, logical focus order) in `test/features/horarios/presentation/accesibilidad_horarios_test.dart`
- [X] T033 [P] Implement end-to-end integration test covering schedule display, differentiated weekly shifts, switching to barrio without schedule, and offline cache notice against Firestore emulator in `integration_test/consulta_horarios_flow_test.dart`
- [X] T034 Verify existing `001` test suite remains green alongside `SeccionHorariosBarrio` (adding `horarioBarriosRepositoryProvider` test overrides if needed in `test/widget_test.dart` and `test/features/barrios/presentation/`) and audit for zero secrets, zero PII, and zero simulated schedules in production
- [X] T035 Run automated quality gates (`dart format .`, `flutter analyze`, `dart format --output=none --set-exit-if-changed .`, `flutter test`, `firebase emulators:exec --only firestore "cd firebase && npm test"`) and verify manual scenarios 1–9 on Android emulator / iOS simulator per `specs/002-horarios-y-funda-por-barrio/quickstart.md` *(confirmado en ejecución local del usuario)*

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Sin dependencias — inicia de inmediato.
- **Foundational (Phase 2)**: Depende de Phase 1 — **BLOQUEA** `US1`–`US3`.
- **User Story 1 (Phase 3 — P1 MVP)**: Depende de Phase 2.
- **User Story 2 (Phase 4 — P1)**: Depende de Phase 2 y extiende `HorarioBarrioController` / `SeccionHorariosBarrio` de `US1`.
- **User Story 3 (Phase 5 — P2)**: Depende de Phase 2 y extiende `fiabilidad_horario.dart`, `horario_barrios_firestore.dart` y widgets de `US1`–`US2`.
- **Polish (Phase 6)**: Depende de `US1`, `US2` y `US3`.

### Parallel Opportunities

- **Phase 1**: `T001` y `T002` en paralelo antes de `T003`.
- **Phase 2**: `T004`, `T005` y `T008` en paralelo; luego `T006`–`T007` y `T010` en paralelo antes de `T009`.
- **US1**: Pruebas `T011`–`T013` en paralelo; luego `T014`–`T016` en paralelo antes de `T017`–`T020`.
- **US2**: `T021`–`T022` en paralelo antes de `T023`–`T025`.
- **US3**: `T026`–`T028` en paralelo antes de `T029`–`T031`.
- **Phase 6**: `T032` y `T033` en paralelo antes de `T034`–`T035`.

---

## Parallel Example: User Story 1

```text
# 1. Pruebas de US1 en paralelo:
T011 [P] [US1] test/features/horarios/domain/proxima_recoleccion_test.dart
T012 [P] [US1] test/features/horarios/presentation/badge_funda_test.dart
T013 [P] [US1] test/features/horarios/presentation/seccion_horarios_barrio_test.dart

# 2. Lógica pura y widgets hoja en paralelo:
T014 [P] [US1] lib/features/horarios/domain/proxima_recoleccion.dart
T015 [P] [US1] lib/features/horarios/presentation/widgets/visual_funda.dart
T016 [P] [US1] lib/features/horarios/presentation/widgets/badge_funda.dart
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Completar **Phase 1 (Setup)** + **Phase 2 (Foundational)**.
2. Completar **Phase 3 (US1)**.
3. **DETENERSE Y VALIDAR**: Ejecutar `flutter analyze`, `flutter test` y validar la tarjeta de próxima recolección + funda accesible en `BarrioActivoScreen` antes de pasar a `US2` y `US3`.

### Incremental Delivery

1. Setup + Foundational → reglas `/horarios_barrio/{barrioId}` y dominio validados.
2. Añadir **US1** → resumen inmediato de próxima recolección, funda y estimación referencial.
3. Añadir **US2** → calendario semanal completo y aislamiento estricto al cambiar de barrio.
4. Añadir **US3** → caché sin conexión, timeout 10 s, vencimiento a los 30 días y turnos parciales.
5. **Phase 6 (Polish)** → accesibilidad `2.0x`, integración end-to-end y ejecución de compuertas.

---

## Notes

- Reutilizar `OrigenDato`, `Fiabilidad`, `IndicadorEstadoDato`, `EstadoPantalla` y `Reloj` de `001` sin duplicar componentes.
- Todas las horas de `ProximaRecoleccion` se evalúan en **ECT (`UTC-5`)**.
- Nunca copiar horarios de `firebase/seed/horarios.seed.json` a producción.
