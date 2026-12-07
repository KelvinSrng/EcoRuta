---

description: "Lista de tareas ejecutables para Recordatorios locales configurables antes de la recolección"
---

# Tasks: Recordatorios locales configurables antes de la recolección

**Input**: Documentos de diseño en `/specs/004-recordatorios-locales/`
**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [contracts/](./contracts/), [quickstart.md](./quickstart.md)

**Tests**: Se incluyen tareas de pruebas unitarias, de *widgets*, de integración y de verificación nativa real en emulador Android / dispositivo físico / simulador iOS porque la Constitución v2.1.0 (`Workflow`) y [spec.md](./spec.md) (`FR-016`, `SC-007`) exigen cobertura automatizada (`flutter test`) y validación nativa real fuera de navegador web.

**Organization**: Las tareas se agrupan por historia de usuario (`US1`–`US4`) sobre el proyecto Flutter + Firebase implementado en `001`–`003`, sin añadir colecciones ni escrituras en Cloud Firestore.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Puede ejecutarse en paralelo (archivos distintos, sin dependencia de tareas incompletas).
- **[Story]**: Historia de usuario (`[US1]`, `[US2]`, `[US3]`, `[US4]`), únicamente en fases de historias.
- Todas las tareas incluyen rutas exactas de archivos en el repositorio.

## Path Conventions

- Módulo nuevo `lib/features/recordatorios/` y pruebas `test/features/recordatorios/` sobre la raíz Flutter existente, integrando `lib/core/`, `lib/app.dart`, `lib/features/barrios/` y configuración nativa en `android/` e `ios/`.

---

## Phase 1: Setup (Dependencies & Native Android/iOS Configuration)

**Purpose**: Añadir dependencias locales mínimas (`flutter_local_notifications`, `timezone`, `permission_handler`) y configurar capacidades nativas de notificaciones en Android e iOS sin afectar Firebase ni `firestore.rules`.

- [X] T001 Add `flutter_local_notifications: ^19.5.0`, `timezone: ^0.10.0`, and `permission_handler: ^12.0.1` to `pubspec.yaml` and run `flutter pub get`
- [X] T002 [P] Enable `isCoreLibraryDesugaringEnabled = true` (`JavaVersion.VERSION_11`) and add `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")` in `android/app/build.gradle.kts`
- [X] T003 [P] Declare `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED` permissions plus `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver` receivers (`android:exported="false"`) in `android/app/src/main/AndroidManifest.xml`
- [X] T004 [P] Configure `UNUserNotificationCenter.current().delegate = self` for iOS local notification foreground/action handling in `ios/Runner/AppDelegate.swift` (paired with macOS `ios/Podfile` `PERMISSION_NOTIFICATIONS=1` instructions in `specs/004-recordatorios-locales/quickstart.md`)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Textos en español de Loja, entidades de dominio, contrato y persistencia local segura en `SharedPreferences`, adaptadores nativos con guardias Web/VM y *fixtures* con *fakes* deterministas.

**⚠️ CRITICAL**: Ninguna historia de usuario (`US1`–`US4`) puede comenzar hasta completar esta fase.

- [X] T005 [P] Add Spanish (Loja) strings for reminder summary card, `/recordatorios` screen, 4 lead-time options (`15 minutos`, `30 minutos`, `1 hora`, `2 horas`), *just-in-time* permission rationale, visual alternative guide, reconciliation notices, OS notification title/body with referential disclaimer, all 8 exception states, and `Semantics` labels in `lib/core/textos/textos_es.dart`
- [X] T006 [P] Define pure domain types `AnticipacionRecordatorio` in `lib/features/recordatorios/domain/anticipacion_recordatorio.dart`, `EstadoConfiguracionLocal` and `ConfiguracionRecordatorios` in `lib/features/recordatorios/domain/configuracion_recordatorios.dart`, `EstadoPermisoNotificacion` in `lib/features/recordatorios/domain/estado_permiso_notificacion.dart`, and `TurnoProgramable` + `AdvertenciaDatosRecordatorio` in `lib/features/recordatorios/domain/turno_programable.dart`
- [X] T007 [P] Define sealed `EstadoRecordatorios` (loading plus all 8 `FR-013` states with `MotivoSinBarrio`, `MotivoSinHorariosProgramables`, `TipoOperacionRecordatorio`) in `lib/features/recordatorios/domain/estado_recordatorios.dart` and contracts `PreferenciaRecordatoriosStore`, `ProgramadorNotificacionesLocales` (with `ExcepcionProgramacionLocal` and `ExcepcionPlataformaNoSoportada`), and `GestorPermisoNotificaciones` in `lib/features/recordatorios/domain/preferencia_recordatorios_store.dart`, `lib/features/recordatorios/domain/programador_notificaciones_locales.dart`, and `lib/features/recordatorios/domain/gestor_permiso_notificaciones.dart` (depends on T006)
- [X] T008 [P] Create shared test fixtures and deterministic fakes (`FakeProgramadorNotificacionesLocales` and `FakeGestorPermisoNotificaciones` supporting OS errors, permanent denial, revocation, and system settings return) in `test/fixtures/recordatorios_fixture.dart` (depends on T006, T007)
- [X] T009 [P] Write unit tests for `PreferenciaRecordatoriosSharedPrefs` covering empty state, save/read round-trip, `permisoSolicitadoPreviamente`, and safe cleanup of corrupt JSON / invalid lead time / missing `barrioIdVinculado` in `test/features/recordatorios/data/preferencia_recordatorios_shared_prefs_test.dart` (depends on T006, T008)
- [X] T010 Implement `PreferenciaRecordatoriosSharedPrefs` persisting `ecoruta.recordatorios_locales.v1` with safe corrupt-data recovery in `lib/features/recordatorios/data/preferencia_recordatorios_shared_prefs.dart` (depends on T007, T009)
- [X] T011 Implement native adapters `ProgramadorNotificacionesNativo` (`flutter_local_notifications ^19.5.0`, `timezone ^0.10.0` `America/Guayaquil`, channel `ecoruta_recordatorios_recoleccion`, `AndroidScheduleMode.inexactAllowWhileIdle`, `DateTimeComponents.dayOfWeekAndTime`, plus explicit `ProgramadorNoSoportadoWeb` and safe desktop/VM guard) in `lib/features/recordatorios/data/programador_notificaciones_nativo.dart`, `GestorPermisoNotificacionesNativo` (`permission_handler ^12.0.1` + `openAppSettings()` + Web/VM guards) in `lib/features/recordatorios/data/gestor_permiso_notificaciones_nativo.dart`, and Riverpod providers in `lib/features/recordatorios/application/providers.dart` (depends on T001, T007, T010)

**Checkpoint**: Fundación lista — dependencias nativas, textos, entidades, persistencia segura, interfaces y adaptadores validados.

---

## Phase 3: User Story 1 - Activación y configuración de recordatorios locales desde el barrio activo (Priority: P1) 🎯 MVP

**Goal**: Calcular avisos locales en hora oficial de Loja (`ECT = UTC-5`) desde los turnos confirmados del barrio activo (`001`/`002`), mostrar tarjeta resumen compacta (`TarjetaResumenRecordatorios`) en `"Tu barrio en Loja"` (`Q1`), abrir `/recordatorios` (`RecordatoriosScreen`) con configuración unificada por barrio (`Q2`) y cuatro opciones fijas de anticipación (`Q5`), activar recordatorios reales en el SO con nota referencial y persistir localmente entre sesiones.

**Independent Test**: Con un barrio activo y horario confirmado (incluyendo múltiples turnos en un mismo día, cruce de medianoche y turno de hoy cuya hora de aviso ya pasó), abrir `"Tu barrio en Loja"`, navegar desde `TarjetaResumenRecordatorios` a `/recordatorios`, seleccionar anticipación, activar recordatorios y verificar próximo aviso calculado, alertas programadas en el programador local, nota referencial, trazabilidad y persistencia local.

### Tests for User Story 1

> **NOTE: Escribir primero estas pruebas y verificar que fallen antes de completar la implementación**

- [X] T012 [P] [US1] Write unit tests for `CalculadoraAvisosRecordatorio` covering eligible shift projection, midnight wrap (`01:00` with `2 h` lead time -> `23:00` previous day), past-today alert roll-forward to next occurrence, multiple shifts on the same day with distinct deterministic 31-bit IDs, and Loja UTC-5 wall-clock calculation in `test/features/recordatorios/domain/calculadora_avisos_recordatorio_test.dart`
- [X] T013 [P] [US1] Write controller unit tests for `RecordatoriosController` covering initial `RecordatoriosSinConfigurar`, unified barrio activation (`activarRecordatorios()`), lead-time options (`min15`, `min30`, `h1`, `h2`), and local persistence across controller rebuilds in `test/features/recordatorios/application/recordatorios_controller_test.dart`
- [X] T014 [P] [US1] Write widget tests for `TarjetaResumenRecordatorios` in `test/features/recordatorios/presentation/tarjeta_resumen_recordatorios_test.dart` and `RecordatoriosScreen` (`SinConfigurar`, 4-option `SelectorAnticipacion`, referential estimate disclaimer, `BadgeFunda` multi-shift list, and activation to `RecordatoriosActivos`) in `test/features/recordatorios/presentation/recordatorios_screen_test.dart`

### Implementation for User Story 1

- [X] T015 [P] [US1] Implement pure `CalculadoraAvisosRecordatorio` (separating eligible shifts with confirmed window & bag from excluded incomplete shifts `cantidadTurnosExcluidos`, deterministic 31-bit FNV-1a notification IDs, midnight wrap handling, and Loja ECT next-occurrence calculation) in `lib/features/recordatorios/domain/calculadora_avisos_recordatorio.dart` (depends on T006)
- [X] T016 [US1] Implement core `RecordatoriosController` (`AsyncNotifier<EstadoRecordatorios>`) watching `barrioActivoControllerProvider` and `horarioBarrioControllerProvider` with serialized operations for `activarRecordatorios()` and initial `seleccionarAnticipacion()` in `lib/features/recordatorios/application/recordatorios_controller.dart` (depends on T010, T011, T015)
- [X] T017 [P] [US1] Build accessible `SelectorAnticipacion` (`15m`, `30m`, `1h`, `2h` with `>= 48×48 dp` touch targets) in `lib/features/recordatorios/presentation/widgets/selector_anticipacion.dart` and `TarjetaProximoAviso` (next scheduled/preview alert, midnight-wrap notice, `BadgeFunda`, and referential window disclaimer) in `lib/features/recordatorios/presentation/widgets/tarjeta_proximo_aviso.dart`
- [X] T018 [P] [US1] Build compact `TarjetaResumenRecordatorios` (`Q1`, multimodal icon + text + color and `>= 48×48 dp` navigation button) in `lib/features/recordatorios/presentation/widgets/tarjeta_resumen_recordatorios.dart`
- [X] T019 [US1] Build base `RecordatoriosScreen` (`/recordatorios`) rendering barrio header, referential estimate notice, `SelectorAnticipacion`, `TarjetaProximoAviso`, programmable shift list, traceability (`fuente` + `actualizadoEl`), and `SinConfigurar` / `Activos` views in `lib/features/recordatorios/presentation/recordatorios_screen.dart` (depends on T016, T017)
- [X] T020 [US1] Register `EcoRutaApp.rutaRecordatorios = '/recordatorios'` in `lib/app.dart` and integrate `TarjetaResumenRecordatorios` below `SeccionHorariosBarrio` in `lib/features/barrios/presentation/barrio_activo_screen.dart` without breaking existing `001`/`002`/`003` widgets or keys (depends on T018, T019)

**Checkpoint**: US1 es completamente funcional y verificable de forma independiente (MVP de configuración y activación local de recordatorios desde `"Tu barrio en Loja"`).

---

## Phase 4: User Story 2 - Permisos en el momento oportuno y alternativa visual ante permiso denegado (Priority: P1)

**Goal**: No solicitar permiso de notificaciones al iniciar o consultar pasivamente; mostrar explicación previa en español de Loja justo al intentar activar o reanudar; ante denegación temporal, permanente, revocación externa o navegador web, comunicar `"Permiso no concedido"` sin afirmar alertas en segundo plano, presentar la alternativa visual útil dentro de la app y ofrecer acceso opcional a ajustes del sistema con revalidación al volver.

**Independent Test**: Comprobar 0 llamadas a `solicitarJustInTime()` en apertura inicial; probar flujo de `DialogoPermisoJustInTime` (`"Ahora no"` vs `"Continuar"`), rechazo simple, rechazo permanente con botón `"Abrir ajustes del sistema"`, revocación externa detectada al reanudar, visualización de hora sugerida en `TarjetaAlternativaVisual` y prohibición estricta de mostrar estado activo en segundo plano.

### Tests for User Story 2

- [X] T021 [P] [US2] Expand controller unit tests in `test/features/recordatorios/application/recordatorios_controller_test.dart` covering passive read-only status checks on startup, `just-in-time` permission request on activation, denied vs permanently denied vs Web unsupported handling, external permission revocation detected via `revalidarEstadoYPermiso()`, and granting permission via settings recovery
- [X] T022 [P] [US2] Expand widget tests in `test/features/recordatorios/presentation/recordatorios_screen_test.dart` covering `DialogoPermisoJustInTime` (`"Ahora no"` cancels without requesting OS permission; `"Continuar"` proceeds), `"Permiso no concedido"` multimodal indicator (never claiming background alerts), `TarjetaAlternativaVisual` suggested prep time synced with lead-time selector, `"Abrir ajustes del sistema"` button, and Web unsupported disclaimer

### Implementation for User Story 2

- [X] T023 [P] [US2] Build `DialogoPermisoJustInTime` (scrollable Loja-Spanish rationale modal explaining local alerts without account or GPS, `>= 48 dp` actions) in `lib/features/recordatorios/presentation/widgets/dialogo_permiso_just_in_time.dart` and `TarjetaAlternativaVisual` (in-app visual prep-time card explicitly stating alerts are NOT scheduled in background) in `lib/features/recordatorios/presentation/widgets/tarjeta_alternativa_visual.dart`
- [X] T024 [US2] Extend `RecordatoriosController` with `just-in-time` permission coordination, `revalidarEstadoYPermiso()` (handling external grant/revocation), `abrirAjustesSistema()`, and `PlataformaWebNoSoportada` error-free state mapping in `lib/features/recordatorios/application/recordatorios_controller.dart` (depends on T016)
- [X] T025 [US2] Integrate `DialogoPermisoJustInTime`, `TarjetaAlternativaVisual`, `WidgetsBindingObserver` (`AppLifecycleState.resumed`), `"Abrir ajustes del sistema"`, and `"Permiso no concedido"` UI state into `lib/features/recordatorios/presentation/recordatorios_screen.dart` and `lib/features/recordatorios/presentation/widgets/tarjeta_resumen_recordatorios.dart` (depends on T023, T024)

**Checkpoint**: US1 y US2 funcionan juntas con privacidad, permisos *just-in-time* y alternativa visual ante rechazo o revocación.

---

## Phase 5: User Story 3 - Pausa, reinicio/reprogramación, cancelación reversible y reconciliación automática (Priority: P1)

**Goal**: Permitir pausar temporalmente, reanudar/reprogramar, cambiar anticipación en caliente y cancelar definitivamente de forma inmediata y reversible, y reconciliar automáticamente las alertas programadas cuando la persona cambie de barrio (`Q3`), cambie la anticipación, se actualicen los horarios (`002`) o su barrio deje de estar vigente (`BarrioYaNoVigente`).

**Independent Test**: Activar recordatorios para Barrio A, pausar (verificando `cancelAll` y conservación de anticipación), reanudar/reprogramar, cambiar anticipación en caliente, cambiar a Barrio B programable (verificando cancelación de A y reprogramación automática de B con banner de actualización) y luego a Barrio C no programable / `BarrioYaNoVigente` (verificando cancelación sin conservar alertas previas), y cancelar definitivamente volviendo a `SinConfigurar`.

### Tests for User Story 3

- [X] T026 [P] [US3] Expand controller unit tests in `test/features/recordatorios/application/recordatorios_controller_test.dart` covering `pausarRecordatorios()`, `reanudarRecordatorios()`, `reprogramarRecordatorios()`, `cancelarRecordatorios()`, lead-time changes while active or paused, barrio switch `Barrio A -> Barrio B` (programmable per Q3 and non-programmable), schedule mutation reconciliation, `BarrioYaNoVigente` alert cleanup, and rapid repeated tap serialization
- [X] T027 [P] [US3] Expand widget tests in `test/features/recordatorios/presentation/recordatorios_screen_test.dart` verifying `"Pausar recordatorios"`, `"Recordatorios pausados"`, `"Reanudar recordatorios"`, `"Reprogramar"`, `"Cancelar definitivamente"`, live lead-time switching, and reconciliation banner (`"Recordatorios actualizados para ..."`)

### Implementation for User Story 3

- [X] T028 [US3] Implement `pausarRecordatorios()`, `reanudarRecordatorios()`, `reprogramarRecordatorios()`, `cancelarRecordatorios()` (persisting `estado: sinConfigurar` with `barrioIdVinculado: null` while preserving `permisoSolicitadoPreviamente`), and automatic reconciliation (`_reconciliarPorCambioDeContexto`) on barrio switch (`Q3`), lead-time changes, `002` schedule updates, and `BarrioYaNoVigente` in `lib/features/recordatorios/application/recordatorios_controller.dart` (depends on T024)
- [X] T029 [US3] Wire pause, resume/reprogram, live lead-time switching, definitive cancel action, and reconciliation notice banner into `lib/features/recordatorios/presentation/recordatorios_screen.dart` and `lib/features/recordatorios/presentation/widgets/tarjeta_resumen_recordatorios.dart` (depends on T025, T028)

**Checkpoint**: US1, US2 y US3 ofrecen ciclo de vida completo reversible y reconciliación coherente sin alertas obsoletas.

---

## Phase 6: User Story 4 - Honestidad ante datos faltantes, no confirmados, en caché, vencidos o errores del dispositivo (Priority: P2)

**Goal**: Respetar estrictamente la verificabilidad de `001`/`002` bloqueando programación ante `Sin barrio activo`, `Sin horarios publicados`, `noConfirmado`, `incompleto` o turnos sin ventana estimada; permitir programar/mantener bajo advertencia persistente cuando los datos confirmados provienen de `caché` o superan el umbral vigente (`> 30 días` de `002` / `> 90 días` de `001`) (`Q4`); y reportar con honestidad errores del dispositivo al programar/reprogramar/cancelar sin simular éxito.

**Independent Test**: Probar los 8 estados de `FR-013`: sin barrio activo (`BarrioSinSeleccion`, `BarrioYaNoVigente`, `BarrioNoVerificable`), sin horarios publicados, `noConfirmado` o `incompleto`, turno sin ventana confirmada, datos confirmados en `caché` o vencidos (`> 30 días`) con banner persistente + `"Reintentar"` (`Q4`), y fallo simulado del dispositivo al programar y cancelar sin afirmar éxito falso.

### Tests for User Story 4

- [X] T030 [P] [US4] Expand controller unit tests in `test/features/recordatorios/application/recordatorios_controller_test.dart` covering `RecordatoriosSinBarrioActivo` (`BarrioSinSeleccion`/`BarrioYaNoVigente` canceling previous alerts vs `BarrioNoVerificable` preserving confirmed OS alerts with retry), `RecordatoriosSinHorariosProgramables` (`sinCalendarioPublicado`, `barrioNoConfirmado`, `barrioIncompleto`, `horarioNoConfirmado`, `horarioIncompleto`, `sinTurnosConVentana`, `sinConexionSinDatos`, `errorConsultaHorario`), mixed schedule excluding shifts without window while scheduling valid shifts (`cantidadTurnosExcluidos`), `AdvertenciaDatosRecordatorio` on `cache` / `> 30d` stale (`Q4`), and `ExcepcionProgramacionLocal` on schedule, pause, and cancel
- [X] T031 [P] [US4] Expand widget tests in `test/features/recordatorios/presentation/recordatorios_screen_test.dart` and `test/features/recordatorios/presentation/tarjeta_resumen_recordatorios_test.dart` verifying all 8 `FR-013` states with multimodal indicators (`icono + texto + color`), `AdvertenciaDatosRecordatorio` banner (`Datos guardados sin conexión` / `Información vencida: puede haber cambiado` / excluded incomplete shifts + original `fuente` & `actualizadoEl` + `"Reintentar"`), and `RecordatoriosErrorDispositivo` retry flow

### Implementation for User Story 4

- [X] T032 [US4] Complete strict `001`/`002` verifiability gating (`SinBarrioActivo` distinguishing destructive cleanup on `BarrioYaNoVigente`/`BarrioSinSeleccion` from retryable preservation on `BarrioNoVerificable`, `SinHorariosProgramables` across all `MotivoSinHorariosProgramables`, mixed-shift partial exclusion with `cantidadTurnosExcluidos`, `AdvertenciaDatosRecordatorio` per `Q4`, and honest `RecordatoriosErrorDispositivo` error handling) in `lib/features/recordatorios/application/recordatorios_controller.dart` (depends on T028)
- [X] T033 [US4] Implement UI views and recovery actions for `RecordatoriosSinBarrioActivo`, `RecordatoriosSinHorariosProgramables`, persistent `AdvertenciaDatosRecordatorio` banner (`Datos guardados sin conexión` / `Información vencida: puede haber cambiado` / excluded incomplete shifts + original `fuente` & `actualizadoEl` + `"Reintentar"`), and `RecordatoriosErrorDispositivo` across `lib/features/recordatorios/presentation/recordatorios_screen.dart`, `lib/features/recordatorios/presentation/widgets/tarjeta_resumen_recordatorios.dart`, and `lib/features/barrios/presentation/barrio_activo_screen.dart` (adding compact `"Sin barrio activo"` card in `BarrioSinSeleccion`, `BarrioYaNoVigente`, and `BarrioNoVerificable` without emitting `texto_fuente_barrio`/`texto_actualizado_barrio`, while keeping `SeleccionBarrioScreen` `boton_funciones_deshabilitado` per `001 FR-002a`) (depends on T020, T029, T032)

**Checkpoint**: Las 4 historias cumplen `FR-001`–`FR-019` y todos los 8 estados obligatorios de `FR-013`.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Accesibilidad integral (`textScaler: 2.0`, `320×640`, `>= 48×48 dp`, `Semantics`), prueba de flujo end-to-end, compatibilidad con suites `001`–`003`, auditoría de privacidad/no simulación y ejecución de compuertas automatizadas + verificación nativa real en emulador/dispositivo.

- [X] T034 [P] Write accessibility and responsive layout widget tests (`textScaler: 2.0`, zero overflow on `320×640` viewport, `SafeArea`, `>= 48×48 dp` touch targets on `TarjetaResumenRecordatorios`, `SelectorAnticipacion`, `DialogoPermisoJustInTime`, and action buttons, plus `Semantics` / `liveRegion` verification) in `test/features/recordatorios/presentation/accesibilidad_recordatorios_test.dart`
- [X] T035 [P] Implement end-to-end integration test covering clean startup (no initial permission prompt), navigation from `"Tu barrio en Loja"` to `/recordatorios`, permission denial -> visual alternative, permission grant -> active reminders, pause/resume/cancel, and neighborhood switch reconciliation in `integration_test/recordatorios_flow_test.dart`
- [X] T036 Verify existing `001`, `002`, and `003` test suites (`test/widget_test.dart`, `test/features/barrios/`, `test/features/horarios/`, `test/features/guia_residuos/`) remain green alongside `004` (adding overrides only if needed) and audit for zero secrets, zero PII, zero Cloud Firestore writes, and zero in-memory simulations
- [ ] T037 Run automated quality gates (`dart format .`, `flutter analyze`, `dart format --output=none --set-exit-if-changed .`, `flutter test`) and execute the real native verification checklist (scenarios 1–9: *just-in-time* permission, permanent denial -> system settings, background/locked-screen notification delivery, reboot receiver, pause/cancel alarm cleanup, TalkBack + 200 % scale) on Android emulator or physical device / iOS simulator per `specs/004-recordatorios-locales/quickstart.md` *(Compuertas automatizadas y `flutter build apk --debug` completadas y aprobadas; pendiente la ejecución interactiva en emulador/dispositivo real Android e iOS/macOS de los escenarios 1–9 y ejecución en dispositivo de `integration_test/recordatorios_flow_test.dart`)*

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Sin dependencias — inicia de inmediato (`T001` primero para `pubspec.yaml`; `T002`–`T004` en paralelo).
- **Foundational (Phase 2)**: Depende de `T001` — **BLOQUEA** `US1`–`US4`.
- **User Story 1 (Phase 3 — P1 🎯 MVP)**: Depende de Phase 2.
- **User Story 2 (Phase 4 — P1)**: Depende de Phase 2 y extiende `RecordatoriosController` / `RecordatoriosScreen` / `TarjetaResumenRecordatorios` de `US1`.
- **User Story 3 (Phase 5 — P1)**: Depende de Phase 2 y extiende el controlador y pantallas tras `US2`.
- **User Story 4 (Phase 6 — P2)**: Depende de Phase 2 y completa reglas de verificabilidad/advertencias/errores sobre `US1`–`US3`.
- **Polish (Phase 7)**: Depende de `US1`–`US4`.

### User Story Dependencies

- **US1 (`P1`)**: Independiente tras Phase 2 — entrega cálculo de avisos en ECT, tarjeta resumen compacta, `/recordatorios`, anticipación y activación local persistente.
- **US2 (`P1`)**: Integra diálogo *just-in-time*, alternativa visual y apertura de ajustes sobre los componentes de US1; verificable independientemente con *fake* de permisos.
- **US3 (`P1`)**: Integra pausa, reanudación/reprogramación, cancelación definitiva y reconciliación automática ante cambios de barrio/horario.
- **US4 (`P2`)**: Completa los estados sin barrio, sin horarios programables, `caché`/vencidos (`Q4`) y fallos de dispositivo.

### Parallel Opportunities

- **Phase 1**: `T002`, `T003` y `T004` en paralelo junto o después de `T001`.
- **Phase 2**: `T005`, `T006` y `T007` en paralelo; luego `T008` y `T009` en paralelo antes de `T010` → `T011`.
- **US1**: Pruebas `T012`, `T013` y `T014` en paralelo; luego `T015`, `T017` y `T018` en paralelo antes de `T016` → `T019` → `T020`.
- **US2**: `T021`, `T022` y `T023` en paralelo antes de `T024` → `T025`.
- **US3**: `T026` y `T027` en paralelo antes de `T028` → `T029`.
- **US4**: `T030` y `T031` en paralelo antes de `T032` → `T033`.
- **Phase 7**: `T034` y `T035` en paralelo antes de `T036` → `T037`.

---

## Parallel Example: User Story 1

```text
# Lanzar pruebas de US1 en paralelo:
Task: "Unit tests for CalculadoraAvisosRecordatorio in test/features/recordatorios/domain/calculadora_avisos_recordatorio_test.dart"
Task: "Controller tests for RecordatoriosController in test/features/recordatorios/application/recordatorios_controller_test.dart"
Task: "Widget tests for TarjetaResumenRecordatorios and RecordatoriosScreen in test/features/recordatorios/presentation/"

# Lanzar dominio puro y widgets independientes de US1 en paralelo:
Task: "Implement CalculadoraAvisosRecordatorio in lib/features/recordatorios/domain/calculadora_avisos_recordatorio.dart"
Task: "Build SelectorAnticipacion and TarjetaProximoAviso in lib/features/recordatorios/presentation/widgets/"
Task: "Build TarjetaResumenRecordatorios in lib/features/recordatorios/presentation/widgets/tarjeta_resumen_recordatorios.dart"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Completar Phase 1 (Setup nativo y dependencias) + Phase 2 (Foundational).
2. Completar Phase 3 (User Story 1).
3. **STOP and VALIDATE**: Ejecutar `flutter test` sobre US1 y probar activación básica en emulador Android.

### Incremental Delivery

1. Setup + Foundational → Base lista.
2. **US1** → MVP de configuración y activación local desde `"Tu barrio en Loja"`.
3. **US2** → Permisos *just-in-time*, alternativa visual ante rechazo y apertura de ajustes.
4. **US3** → Pausa, reanudación/reprogramación, cancelación reversible y reconciliación por cambio de barrio/horario.
5. **US4** → Bloqueo estricto ante datos faltantes/`no_confirmado`/`incompleto`, advertencias `caché`/vencidos (`>30 días`) y manejo honesto de errores del dispositivo.
6. **Polish** → Accesibilidad `200 %` en `320×640`, flujo integrado, compuertas `flutter analyze`/`dart format`/`flutter test` y matriz nativa en emulador Android.

---

## Notes

- `[P]` = archivos independientes, sin dependencias pendientes.
- `[US#]` = trazabilidad directa a la historia de usuario en [spec.md](./spec.md).
- Ninguna tarea introduce colecciones de Firestore ni datos personales en la nube.
- La aceptación final exige validación nativa real en emulador Android / dispositivo físico / simulador iOS (`T037`), nunca solo Flutter Web.
