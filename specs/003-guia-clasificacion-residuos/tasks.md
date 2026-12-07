---

description: "Lista de tareas ejecutables para Guía oficial de clasificación de residuos por tipo de funda"
---

# Tasks: Guía oficial de clasificación de residuos por tipo de funda

**Input**: Documentos de diseño en `/specs/003-guia-clasificacion-residuos/`
**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [contracts/](./contracts/), [quickstart.md](./quickstart.md)

**Tests**: Se incluyen tareas de pruebas unitarias, de *widgets*, de integración y de reglas de seguridad porque la Constitución v2.1.0 exige `flutter test` y validación de `firestore.rules` con Firebase Local Emulator Suite como compuertas obligatorias.

**Organization**: Las tareas se agrupan por historia de usuario (`US1`, `US2`, `US3`) sobre el proyecto Flutter + Firebase ya implementado en `001` y `002`.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Puede ejecutarse en paralelo (archivos distintos, sin dependencia de tareas incompletas).
- **[Story]**: Historia de usuario (`[US1]`, `[US2]`, `[US3]`), únicamente en fases de historias.
- Todas las tareas incluyen rutas exactas de archivos en el repositorio.

## Path Conventions

- Módulo nuevo `lib/features/guia_residuos/` y pruebas `test/features/guia_residuos/` sobre la raíz Flutter existente, reutilizando `lib/core/`, `lib/features/barrios/` y `lib/features/horarios/`.

---

## Phase 1: Setup (Infrastructure & Security Rules)

**Purpose**: Extender las reglas de seguridad, datos semilla de emulador y pruebas de reglas para `/guia_fundas/{fundaId}` y `/residuos_clasificados/{residuoId}`.

- [X] T001 [P] Add least-privilege public read-only (`get`, `list`) and deny-client-`write` rules for `/guia_fundas/{fundaId}` and `/residuos_clasificados/{residuoId}` in `firestore.rules`
- [X] T002 [P] Create emulator-only seed files marked with `fuente: "Dato de ejemplo (emulador) - Municipio de Loja"` (covering `verde`, `azul`, `negra`, `manejo-especial`, plus stale >90-day, `no_confirmado`, incomplete, and clean-vs-greasy paper items) in `firebase/seed/guia_fundas.seed.json` and `firebase/seed/residuos_clasificados.seed.json`, and extend `firebase/seed/cargar_semilla.js` to load both collections alongside `barrios` and `horarios_barrio`
- [X] T003 Extend security rules tests (`get` and `list` allowed without auth; `create`, `update`, and `delete` denied for anonymous and authenticated clients) for `/guia_fundas` and `/residuos_clasificados` in `firebase/test/firestore.rules.test.js` (depends on T001)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Textos en español de Loja, entidades de dominio, reglas base de fiabilidad (90 días), mapeador Firestore y *fixtures* con pruebas unitarias previas.

**⚠️ CRITICAL**: Ninguna historia de usuario (`US1`–`US3`) puede comenzar hasta completar esta fase.

- [X] T004 [P] Add Spanish waste-guide, `"Sí va"` / `"No va"`, `"Manejo especial (no en fundas domiciliarias)"`, waste-search, unconfirmed-item, unmatched-bag banner, and exception-state strings in `lib/core/textos/textos_es.dart`
- [X] T005 [P] Define domain entities `GuiaFunda` and `CategoriaGuiaConsultada` in `lib/features/guia_residuos/domain/guia_funda.dart` and `DisposicionResiduo`, `ResiduoClasificado`, and `ResiduoConsultado` in `lib/features/guia_residuos/domain/residuo_clasificado.dart`
- [X] T006 [P] Define `FiltroGuiaInicial` in `lib/features/guia_residuos/domain/filtro_guia_inicial.dart`, `GuiaConsultada` and `CategoriaEspecialConsultada` in `lib/features/guia_residuos/domain/guia_consultada.dart`, sealed `EstadoGuiaResiduos` in `lib/features/guia_residuos/domain/estado_guia_residuos.dart`, and `GuiaResiduosRepository` contract in `lib/features/guia_residuos/domain/guia_residuos_repository.dart` (depends on T005)
- [X] T007 [P] Define pure `umbralVigenciaGuia` (90 days), `evaluarFiabilidadCategoria`, and `evaluarFiabilidadResiduo` skeletons in `lib/features/guia_residuos/domain/fiabilidad_guia.dart` (depends on T005)
- [X] T008 [P] Create shared waste-guide fixtures (`Dato de ejemplo` labeled) in `test/fixtures/guia_residuos_fixture.dart` and write unit tests for `GuiaFirestoreMapper` (valid categories/items, missing required names discarded, unknown `disposicion` as `sinClasificacionConfirmada`, unknown confirmation state as `noConfirmado`, `activo: false`, keyword trimming) in `test/features/guia_residuos/data/guia_firestore_mapper_test.dart` (depends on T005)
- [X] T009 Implement strict `GuiaFirestoreMapper` parsing `/guia_fundas/{fundaId}` and `/residuos_clasificados/{residuoId}` without dynamic calls in `lib/features/guia_residuos/data/guia_firestore_mapper.dart` (depends on T005, T008)

**Checkpoint**: Fundación lista — reglas Firestore, entidades, textos y mapper validados; pueden iniciar las historias de usuario.

---

## Phase 3: User Story 1 - Consulta oficial por tipo de funda (qué va y qué no va) (Priority: P1) 🎯 MVP

**Goal**: Abrir `/guia-residuos` tanto de forma general desde `"Elige tu barrio"` y `"Tu barrio en Loja"` (`Q1`) como contextualmente al tocar cualquier funda de `002`, presentando tarjetas expandibles en columna única (`Q3`), listas `"Sí va"` / `"No va"`, categoría propia `"Manejo especial (no en fundas domiciliarias)"` cuando existan ítems publicados (`Q4`) y ocultamiento de instrucciones en registros `no_confirmado` (`Q2`).

**Independent Test**: Abrir `/guia-residuos` desde `"Elige tu barrio"` (sin barrio seleccionado), desde `"Tu barrio en Loja"` y tocando una funda en `002`; verificar categorías oficiales con icono + texto + color, listas `"Sí va"` / `"No va"`, sección `"Manejo especial"` (si existe), categoría `no_confirmado` sin listas categóricas, aviso ante funda sin guía publicada, fuente oficial y fecha de actualización navegables con lector de pantalla.

### Tests for User Story 1

> **NOTE: Escribir primero estas pruebas y verificar que fallen antes de completar la implementación**

- [X] T010 [P] [US1] Write unit tests for `FiltroGuiaInicial` matching (`claveColorFunda` match, normalized `nombreFunda` fallback, unmatched new bag returning `null`, and special-section derivation only when published) in `test/features/guia_residuos/data/catalogo_guia_firestore_test.dart`
- [X] T011 [P] [US1] Write controller unit tests for `GuiaResiduosController` (initial load from repository, reload, and handling empty or unconfirmed categories) in `test/features/guia_residuos/application/guia_residuos_controller_test.dart`
- [X] T012 [P] [US1] Write widget tests covering general navigation from `SeleccionBarrioScreen` and `BarrioActivoScreen`, contextual navigation from `002` `BadgeFunda`, expandable `TarjetaGuiaFunda` (`"Sí va"` / `"No va"` + source/date), `TarjetaManejoEspecial`, `noConfirmado` hiding lists/instructions per Q2, and unmatched-bag banner in `test/features/guia_residuos/presentation/guia_residuos_screen_test.dart`

### Implementation for User Story 1

- [X] T013 [P] [US1] Implement pure contextual bag matching (`resolverCategoriaContextual`) and special-handling section assembly (`construirSeccionEspecial`) in `lib/features/guia_residuos/domain/filtro_guia_inicial.dart` and `lib/features/guia_residuos/domain/guia_consultada.dart`
- [X] T014 [US1] Implement base `CatalogoGuiaFirestore` querying `/guia_fundas` and `/residuos_clasificados` in parallel (`activo == true`, `isFromCache` mapping) in `lib/features/guia_residuos/data/catalogo_guia_firestore.dart` and wire `guiaResiduosRepositoryProvider` in `lib/features/guia_residuos/application/providers.dart` (depends on T009, T013)
- [X] T015 [US1] Implement `GuiaResiduosController` (`AsyncNotifier<EstadoGuiaResiduos>`) and `reintentar()` in `lib/features/guia_residuos/application/guia_residuos_controller.dart` (depends on T014)
- [X] T016 [P] [US1] Build accessible `TarjetaGuiaFunda` (expandable card using `BadgeFunda`, `"Sí va"` / `"No va"` lists, `indicaciones`, traceability, and hiding lists/instructions when `noConfirmado` per Q2) in `lib/features/guia_residuos/presentation/widgets/tarjeta_guia_funda.dart` and `TarjetaManejoEspecial` (`"Manejo especial (no en fundas domiciliarias)"` per Q4) in `lib/features/guia_residuos/presentation/widgets/tarjeta_manejo_especial.dart`
- [X] T017 [US1] Build base `GuiaResiduosScreen` (`/guia-residuos`) displaying contextual banner (when `FiltroGuiaInicial` is unmatched or `noConfirmado`), expandable `TarjetaGuiaFunda` cards, and `TarjetaManejoEspecial` in a single vertical scroll in `lib/features/guia_residuos/presentation/guia_residuos_screen.dart` (depends on T015, T016)
- [X] T018 [US1] Wire `EcoRutaApp.rutaGuiaResiduos` in `lib/app.dart`, add general entry buttons in `lib/features/barrios/presentation/seleccion_barrio_screen.dart` (`Key('boton_abrir_guia_sin_barrio')` inside `_BannerFuncionesDependientesSinBarrio` `Wrap`) and `lib/features/barrios/presentation/barrio_activo_screen.dart` (`Key('boton_abrir_guia_activo')`), add optional `onTap` + button `Semantics` to `lib/features/horarios/presentation/widgets/badge_funda.dart`, and wire contextual tap navigation from `lib/features/horarios/presentation/widgets/tarjeta_proxima_recoleccion.dart`, `lib/features/horarios/presentation/widgets/lista_turnos_semanales.dart`, and `lib/features/horarios/presentation/widgets/seccion_horarios_barrio.dart` (depends on T017)

**Checkpoint**: US1 es completamente funcional y verificable de forma independiente (MVP de consulta oficial de fundas y acceso contextual desde `002` o general sin barrio).

---

## Phase 4: User Story 2 - Buscador cotidiano de residuos y manejo responsable sin inventar respuestas (Priority: P1)

**Goal**: Buscar residuos cotidianos por nombre o palabra clave (tolerante a tildes, mayúsculas y espacios), distinguir variantes limpio vs contaminado, destacar residuos de manejo especial y prohibir respuestas o fundas inventadas cuando un ítem no existe o es `no_confirmado`.

**Independent Test**: Escribir búsquedas como `"  CASCARAS "`, `"botella plastica"`, `"carton grasa"`, `"pilas"`, un residuo `no_confirmado` y `"termo roto"`; comprobar coincidencia exacta sin tildes/espacios, tarjetas claras con trazabilidad, ocultamiento de funda en `no_confirmado` y aviso explícito sin clasificación confirmada cuando no haya coincidencias.

### Tests for User Story 2

- [X] T019 [P] [US2] Write unit tests for `BuscadorResiduos` covering `normalizarTexto` tolerance (`"  CASCARAS "`, `"plastico"`), multi-word token matching (`"carton grasa"`), clean-vs-greasy disambiguation, prefix-first + alphabetical ordering, and zero-match empty results in `test/features/guia_residuos/domain/buscador_residuos_test.dart`
- [X] T020 [P] [US2] Expand controller unit tests in `test/features/guia_residuos/application/guia_residuos_controller_test.dart` and widget tests in `test/features/guia_residuos/presentation/guia_residuos_screen_test.dart` covering live search filtering, `"Limpiar búsqueda"`, `manejoEspecial` card warning, `noConfirmado` / `sinClasificacionConfirmada` hiding bag and note per Q2, and explicit no-confirmed-classification empty search state (`FR-006`)

### Implementation for User Story 2

- [X] T021 [P] [US2] Implement pure `BuscadorResiduos` reusing `normalizarTexto` from `lib/core/texto/normalizar_texto.dart` (exact substring + multi-token subset across `nombre` and `palabrasClave`, without fuzzy extrapolation) in `lib/features/guia_residuos/domain/buscador_residuos.dart`
- [X] T022 [US2] Add `BusquedaResiduoNotifier` (`busquedaResiduoProvider`) and `residuosFiltradosProvider` in `lib/features/guia_residuos/application/guia_residuos_controller.dart` (depends on T021)
- [X] T023 [P] [US2] Build accessible `CampoBusquedaResiduo` in `lib/features/guia_residuos/presentation/widgets/campo_busqueda_residuo.dart` and `TarjetaResiduo` (showing `BadgeFunda` for confirmed `enFunda`, amber `manejoEspecial` warning without household bag, and hiding bag/note with `"Pendiente de confirmación municipal"` for `noConfirmado`/`sinClasificacionConfirmada` per Q2) in `lib/features/guia_residuos/presentation/widgets/tarjeta_residuo.dart`
- [X] T024 [US2] Integrate top `CampoBusquedaResiduo`, filtered `TarjetaResiduo` list, and `"Sin clasificación confirmada"` empty search notice (with `"Limpiar búsqueda"` and category browsing recovery) into `lib/features/guia_residuos/presentation/guia_residuos_screen.dart` (depends on T022, T023)

**Checkpoint**: US1 y US2 funcionan juntas con exploración por funda, acceso contextual desde `002`, buscador cotidiano tolerante y manejo honesto sin respuestas inventadas.

---

## Phase 5: User Story 3 - Trazabilidad, acceso sin conexión y estados de datos vencidos o incompletos (Priority: P2)

**Goal**: Garantizar trazabilidad oficial, acceso offline desde caché de Firestore (manteniendo fuente y fecha originales + `"Reintentar"`), corte de red a los 10 s, umbral de vigencia de **90 días** (`Q5`) y manejo honesto de catálogo vacío o registros incompletos.

**Independent Test**: Probar estado cargando con `liveRegion`, modo sin conexión con y sin caché (incluyendo búsqueda offline), timeout de 10 s, error de servicio, registros >90 días (`vencido`), registros `no_confirmado`, registros sin `fuente`/`actualizadoEl`/`nombreFunda` (`incompleto`) y catálogo vacío; comprobar mensajes en español de Loja con icono + texto + color y botones útiles.

### Tests for User Story 3

- [X] T025 [P] [US3] Write unit tests for `evaluarFiabilidadCategoria` and `evaluarFiabilidadResiduo` verifying strict priority (`noConfirmado` → `incompleto` missing `fuente`/`actualizadoEl`/future >1d/missing confirmed lists or missing `nombreFunda` → `vencido` >90d vs exact 90d boundary → `vigente`, plus linked `GuiaFunda.noConfirmado` propagation) using injected `Reloj` in `test/features/guia_residuos/domain/fiabilidad_guia_test.dart`
- [X] T026 [P] [US3] Expand repository tests in `test/features/guia_residuos/data/catalogo_guia_firestore_test.dart` covering `Source.server` success, `GuiaCatalogoVacio` when server returns zero active documents in both collections, 10 s `TimeoutException` fallback to `Source.cache`, `unavailable` fallback to `Source.cache`, `GuiaSinConexionSinDatos`, and `GuiaError` (`tiempoAgotado` vs `servicio`)
- [X] T027 [P] [US3] Expand widget tests in `test/features/guia_residuos/presentation/guia_residuos_screen_test.dart` covering all 6 `FR-011` states (`GuiaCargando` with `Semantics(liveRegion: true)`, `GuiaError`, `OrigenDato.cache` preserving original date + `"Reintentar"` + offline search, `GuiaSinConexionSinDatos`, `GuiaCatalogoVacio`, >90-day stale warnings, and `incompleto` cards without inventing fields)

### Implementation for User Story 3

- [X] T028 [US3] Complete full `evaluarFiabilidadCategoria` and `evaluarFiabilidadResiduo` rules (90-day threshold, Q2 `noConfirmado` precedence, linked category confirmation check, missing fields) in `lib/features/guia_residuos/domain/fiabilidad_guia.dart`
- [X] T029 [US3] Implement 10 s `timeout` on `Source.server` → `Source.cache` fallback, `unavailable` vs `TimeoutException` vs `servicio` distinction, and `GuiaCatalogoVacio` handling in `lib/features/guia_residuos/data/catalogo_guia_firestore.dart` (depends on T028)
- [X] T030 [US3] Integrate reused `IndicadorEstadoDato` (`origen` + `fiabilidad` preserving original `actualizadoEl`), `EstadoPantalla` loading/error/offline/empty views with `liveRegion` and `"Reintentar"`, and `"Funda pendiente de confirmación"` / `"Información incompleta o sin confirmar"` fallback labels across `lib/features/guia_residuos/presentation/guia_residuos_screen.dart`, `lib/features/guia_residuos/presentation/widgets/tarjeta_guia_funda.dart`, `lib/features/guia_residuos/presentation/widgets/tarjeta_manejo_especial.dart`, and `lib/features/guia_residuos/presentation/widgets/tarjeta_residuo.dart`

**Checkpoint**: Las 3 historias cumplen todos los requisitos `FR-001`–`FR-016` y estados de excepción de `003`.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Accesibilidad integral (`textScaler: 2.0`, `320×640`), flujo end-to-end contra emulador, compatibilidad con suites `001` y `002`, auditoría y ejecución de todas las compuertas constitucionales.

- [X] T031 [P] Add accessibility and large-text widget tests (`textScaler: 2.0`, zero overflow on `320×640` viewport, ≥48 dp touch targets across entry buttons, expandable cards, search field, clear button, and contextual `BadgeFunda` tap, and `Semantics` expand/collapse announcements) in `test/features/guia_residuos/presentation/accesibilidad_guia_test.dart`
- [X] T032 [P] Implement end-to-end integration test covering general access without barrio, contextual opening from `002` bag badge, tolerant search, special-handling item, unconfirmed/nonexistent item notice, and offline cache against Firestore emulator in `integration_test/guia_residuos_flow_test.dart`
- [X] T033 Verify existing `001` and `002` test suites remain green alongside the new `003` entry points and clickable `BadgeFunda` (`test/widget_test.dart`, `test/features/barrios/`, `test/features/horarios/`, adding `guiaResiduosRepositoryProvider` test overrides if needed) and audit for zero secrets, zero PII, and zero simulated data in production
- [ ] T034 Run automated quality gates (`dart format .`, `flutter analyze`, `dart format --output=none --set-exit-if-changed .`, `flutter test`, `firebase emulators:exec --only firestore "cd firebase && npm test"`) and verify manual scenarios 1–9 on Android emulator / iOS simulator per `specs/003-guia-clasificacion-residuos/quickstart.md` *(pendiente ejecutar en terminal local por restricciones del sandbox)*

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Sin dependencias — inicia de inmediato.
- **Foundational (Phase 2)**: Depende de Phase 1 — **BLOQUEA** `US1`–`US3`.
- **User Story 1 (Phase 3 — P1 MVP)**: Depende de Phase 2.
- **User Story 2 (Phase 4 — P1)**: Depende de Phase 2 y extiende `GuiaResiduosController` / `GuiaResiduosScreen` de `US1`.
- **User Story 3 (Phase 5 — P2)**: Depende de Phase 2 y extiende `fiabilidad_guia.dart`, `catalogo_guia_firestore.dart` y widgets de `US1`–`US2`.
- **Polish (Phase 6)**: Depende de `US1`, `US2` y `US3`.

### Parallel Opportunities

- **Phase 1**: `T001` y `T002` en paralelo antes de `T003`.
- **Phase 2**: `T004`, `T005`, `T006`, `T007` y `T008` en paralelo (respetando dependencias internas en modelos) antes de `T009`.
- **US1**: Pruebas `T010`–`T012` en paralelo; luego `T013` y `T016` en paralelo mientras avanzan `T014`–`T015` → `T017` → `T018`.
- **US2**: `T019`–`T020` en paralelo; luego `T021` y `T023` en paralelo antes de `T022` → `T024`.
- **US3**: `T025`–`T027` en paralelo antes de `T028` → `T029` → `T030`.
- **Phase 6**: `T031` y `T032` en paralelo antes de `T033` → `T034`.

---

## Parallel Example: User Story 1

```text
# Lanzar juntas las pruebas iniciales de US1:
- T010 [P] [US1] test/features/guia_residuos/data/catalogo_guia_firestore_test.dart
- T011 [P] [US1] test/features/guia_residuos/application/guia_residuos_controller_test.dart
- T012 [P] [US1] test/features/guia_residuos/presentation/guia_residuos_screen_test.dart

# Lanzar en paralelo lógica contextual y tarjetas independientes:
- T013 [P] [US1] filtro_guia_inicial.dart + guia_consultada.dart
- T016 [P] [US1] tarjeta_guia_funda.dart + tarjeta_manejo_especial.dart
```

---

## Implementation Strategy

### MVP First (Solo User Story 1)

1. Completar **Phase 1: Setup** (`T001`–`T003`) y **Phase 2: Foundational** (`T004`–`T009`).
2. Completar **Phase 3: User Story 1** (`T010`–`T018`).
3. **DETENER y VALIDAR US1**: Correr `flutter test` sobre `guia_firestore_mapper_test.dart`, `catalogo_guia_firestore_test.dart`, `guia_residuos_controller_test.dart` y `guia_residuos_screen_test.dart`, además de verificar el flujo general y contextual desde `002` en el emulador.

### Incremental Delivery

1. **Setup + Foundational** → reglas Firestore `/guia_fundas` y `/residuos_clasificados`, semilla, entidades y mapper validados.
2. **US1 (P1 MVP)** → consulta por funda, sección de manejo especial, ocultamiento de instrucciones `no_confirmado`, entradas desde `001`/`002` → verificar de forma independiente.
3. **US2 (P1)** → buscador tolerante de residuos cotidianos y manejo sin respuestas inventadas → verificar de forma independiente.
4. **US3 (P2)** → caché offline con fechas originales, corte a los 10 s, umbral de vigencia de 90 días y estados de excepción completos → verificar de forma independiente.
5. **Polish** → accesibilidad al 200%, `integration_test`, compatibilidad completa con `001` y `002`, y compuertas finales (`flutter analyze`, `dart format`, `flutter test`, `npm test`).
