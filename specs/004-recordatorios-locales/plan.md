# Implementation Plan: Recordatorios locales configurables antes de la recolección

**Branch**: `004-recordatorios-locales` | **Date**: 2026-12-03 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/004-recordatorios-locales/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command. See `.specify/templates/plan-template.md` for the execution workflow.

## Summary

Esta especificación construye sobre el barrio activo (`001-seleccion-barrio-y-base-datos`) y sus horarios/fundas (`002-horarios-y-funda-por-barrio`) la gestión local de alertas configurables en el dispositivo antes de la recolección de residuos en Loja, sin cuentas, registro, GPS ni servicios en la nube:

- **Navegación y alcance (aclaraciones Q1, Q2 y Q5)**: Una tarjeta resumen compacta (`TarjetaResumenRecordatorios`) en `"Tu barrio en Loja"` abre la pantalla dedicada `/recordatorios` (`RecordatoriosScreen`), con configuración unificada por barrio activo y cuatro opciones fijas de anticipación (`15 min`, `30 min` por defecto, `1 h`, `2 h` antes de la hora de inicio estimada).
- **Programación nativa real sin simulaciones (`R1`, `R3`)**: Uso de `flutter_local_notifications ^19.5.0` y `timezone ^0.10.0` (`America/Guayaquil`, UTC-5) con `AndroidScheduleMode.inexactAllowWhileIdle` y `DateTimeComponents.dayOfWeekAndTime`, desugaring habilitado en Android y delegado de notificaciones en iOS. En Flutter Web (`kIsWeb`), un adaptador explícito no soportado impide cualquier simulación en memoria.
- **Permisos *just-in-time* y alternativa visual (`R2`)**: `permission_handler ^12.0.1` consulta el estado pasivamente sin pedir permisos al abrir la app; solicita permiso únicamente al intentar activar/reanudar tras una explicación previa en español de Loja; detecta denegación simple, permanente o revocación externa (`AppLifecycleState.resumed`), muestra una tarjeta visual de preparación dentro de la app sin afirmar alertas en segundo plano y ofrece acceso opcional a `openAppSettings()`.
- **Verificabilidad, reconciliación y persistencia local (`R4`, `R5`, Q3 y Q4)**: Preferencias guardadas únicamente en `SharedPreferences` (`ecoruta.recordatorios_locales.v1`); bloqueo estricto de programación ante `noConfirmado`, `incompleto`, sin barrio activo o sin horario publicado; programación permitida bajo advertencia persistente en `caché` o datos vencidos (`> 30 días` de `002` / `> 90 días` de `001`); reconciliación automática atómica ante cambio de barrio, anticipación, actualización de horarios o retiro del barrio del catálogo.

El análisis técnico detallado está en [research.md](./research.md).

## Technical Context

**Language/Version**: Dart `>= 3.5` (*sound null safety*, `strict-casts/inference/raw-types`) con Flutter estable `>= 3.24` (entorno del proyecto: Flutter `>= 3.35.0` / Dart `>= 3.9.0`, validado sobre Flutter `3.35.7` / Dart `3.9.2`).

**Primary Dependencies**:
- Reutilizadas de `pubspec.yaml`: `flutter`, `flutter_localizations`, `flutter_riverpod: ^2.6.1`, `shared_preferences: ^2.3.5`, `intl: ^0.20.2`, `firebase_core`, `cloud_firestore` (vía `001`/`002`), `flutter_lints`, `mocktail`, `integration_test`.
- Nuevas dependencias estrictamente locales para `004`: `flutter_local_notifications: ^19.5.0`, `timezone: ^0.10.0`, `permission_handler: ^12.0.1`.

**Storage**: Almacenamiento exclusivamente local del dispositivo vía `SharedPreferences` (`ecoruta.recordatorios_locales.v1`), sin cuentas ni escrituras en Cloud Firestore.

**Testing**: `flutter test` (unitarias de cálculo de avisos en ECT/cruce de medianoche/pasados hoy, persistencia y corrupción segura en `SharedPreferences`, controlador Riverpod de reconciliación/permisos/errores de dispositivo, y widget tests en `320×640` con `textScaler: 2.0` y `Semantics`), `integration_test` y verificación nativa obligatoria en emulador Android (o dispositivo físico/simulador iOS) definida en [quickstart.md](./quickstart.md).

**Target Platform**: Android 7.0+ (API 24+, compile/target SDK Flutter 35 con *core library desugaring* y receptores `BOOT_COMPLETED`) e iOS 13.0+ (Flutter Web únicamente para inspección visual, reportando de forma honesta falta de soporte nativo en segundo plano).

**Project Type**: App móvil Flutter modular (extensión `lib/features/recordatorios/` integrada con `lib/features/barrios/` y `lib/features/horarios/`).

**Performance Goals**: Cálculo de avisos y lectura local en `< 10 ms`; reconciliación/programación en `< 500 ms`; desplazamiento fluido a `60 fps`.

**Constraints**: Cero solicitudes de permiso al abrir la app por primera vez; cero simulaciones o temporizadores en memoria presentados como notificaciones del SO; cero cuentas, FCM, Cloud Functions o GPS en segundo plano; `dart analyze` y `dart format --output=none --set-exit-if-changed .` limpios; áreas táctiles `>= 48×48 dp`; sin desbordamientos con escala `2.0` en `320×640`.

**Scale/Scope**: ~1–14 turnos semanales por barrio activo; 4 opciones fijas de anticipación (`15`, `30`, `60`, `120` min); 1 tarjeta resumen compacta (`TarjetaResumenRecordatorios`) + 1 pantalla dedicada `/recordatorios` (`RecordatoriosScreen`) + diálogo explicativo *just-in-time*.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| # | Compuerta (Constitución v2.1.0) | Cómo la cumple este plan | Pre-diseño | Post-diseño |
|---|---------------------------------|---------------------------|------------|-------------|
| I | Móvil primero, accesibilidad, español local | Tarjeta compacta en `"Tu barrio en Loja"` + pantalla dedicada `/recordatorios` en columna única (`SafeArea`), controles `>= 48×48 dp`, sin desbordes a `200 %` en `320×640`, español cotidiano de Loja y `Semantics` + icono + texto + color ([ui-recordatorios.md](./contracts/ui-recordatorios.md)) | ✅ | ✅ |
| II | Verificabilidad y trazabilidad | Bloquea programación en `noConfirmado`, `incompleto`, sin barrio o sin horario; en `caché`/`vencido` (`> 30 días` de `002` / `> 90 días` de `001`) muestra advertencia persistente + fuente/fecha original + `"Reintentar"`; todo aviso incluye carácter estimativo referencial ([data-model.md](./data-model.md)) | ✅ | ✅ |
| III | Aislamiento de simulaciones | Cero temporizadores en memoria presentados como notificaciones del SO; solo declara `"Recordatorios activos"` tras confirmación real del plugin nativo; en Web informa falta de soporte nativo y la aceptación exige verificación en emulador Android o dispositivo/simulador iOS ([quickstart.md](./quickstart.md)) | ✅ | ✅ |
| IV | Privacidad y permisos | Cero cuentas, cero GPS, cero escritura en Firestore; preferencias en `SharedPreferences`; permiso solicitado *just-in-time* con explicación previa; alternativa visual + `openAppSettings()` ante permiso denegado ([local-storage-y-notificaciones.md](./contracts/local-storage-y-notificaciones.md)) | ✅ | ✅ |
| V | Guía de residuos responsable | Muestra `nombreFunda` oficial de `002` sin inventar ni extrapolar horarios o fundas de otro barrio | ✅ | ✅ |
| VI | Experiencia predecible y resiliente | Cubre explícitamente los 8 estados de `FR-013`, acciones reversibles (pausar, reanudar/reprogramar, cambiar anticipación, cancelar) y reconciliación secuencial atómica ante cambios | ✅ | ✅ |
| VII | Simplicidad y arquitectura tipada | Solo añade 3 paquetes locales imprescindibles (`flutter_local_notifications`, `timezone`, `permission_handler`) con separación estricta `domain/` / `data/` / `application/` / `presentation/` | ✅ | ✅ |
| Stack | Flutter + Dart estricto, Firebase mínimo, local | Sin servicios Firebase extra ni cambios a `firestore.rules`; configuración Android (`desugaring`, `POST_NOTIFICATIONS`, `BOOT_COMPLETED`) e iOS (`UNUserNotificationCenter.delegate`) limpia ([research.md](./research.md)) | ✅ | ✅ |
| Workflow | Compuertas de calidad | `dart format`, `flutter analyze`, `flutter test`, `integration_test` y matriz de verificación real en emulador Android ([quickstart.md](./quickstart.md)) | ✅ | ✅ |
| Alcance MVP | Spec 004 del mapa de 5 specs | Excluye FCM, Cloud Functions, cuentas/sincronización en nube, seguimiento/simulación del camión (`005`) y GPS en segundo plano | ✅ | ✅ |

**Resultado**: ✅ Todas las compuertas pasan pre-diseño y post-diseño sin violaciones.

## Project Structure

### Documentation (this feature)

```text
specs/004-recordatorios-locales/
├── spec.md                                      # Especificación y aclaraciones Q1–Q5
├── plan.md                                      # Este archivo (/speckit-plan)
├── research.md                                  # Decisiones técnicas Phase 0
├── data-model.md                                # Entidades, reglas de cálculo y EstadoRecordatorios
├── quickstart.md                                # Compuertas automáticas y validación nativa Android/iOS
├── contracts/
│   ├── local-storage-y-notificaciones.md        # Contrato SharedPreferences, plugin local y permisos
│   └── ui-recordatorios.md                      # Contrato de pantallas, 8 estados y accesibilidad
├── checklists/
│   └── requirements.md                          # Checklist de calidad (16/16 aprobados)
└── tasks.md                                     # Generado por /speckit-tasks
```

### Source Code (repository root)

```text
pubspec.yaml                                     # Añade flutter_local_notifications, timezone, permission_handler

android/app/
├── build.gradle.kts                             # Habilita isCoreLibraryDesugaringEnabled + desugar_jdk_libs:2.1.4
└── src/main/AndroidManifest.xml                 # POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED y receivers locales

ios/Runner/
└── AppDelegate.swift                            # UNUserNotificationCenter.current().delegate = self

lib/
├── app.dart                                     # Añade ruta '/recordatorios' hacia RecordatoriosScreen
├── core/
│   └── textos/textos_es.dart                    # Textos de recordatorios, permisos just-in-time, alternativa visual y 8 estados
└── features/
    ├── barrios/presentation/
    │   └── barrio_activo_screen.dart            # Integra TarjetaResumenRecordatorios en vistas activa y sin barrio
    └── recordatorios/
        ├── domain/
        │   ├── anticipacion_recordatorio.dart   # Enum AnticipacionRecordatorio (15m, 30m, 1h, 2h)
        │   ├── configuracion_recordatorios.dart # ConfiguracionRecordatorios y EstadoConfiguracionLocal
        │   ├── estado_permiso_notificacion.dart # Enum EstadoPermisoNotificacion
        │   ├── turno_programable.dart           # TurnoProgramable y AdvertenciaDatosRecordatorio
        │   ├── calculadora_avisos_recordatorio.dart # Cálculo puro ECT, cruce medianoche, próximo disparo e ID FNV-1a
        │   ├── estado_recordatorios.dart        # Clase sellada EstadoRecordatorios (8 estados + carga)
        │   ├── preferencia_recordatorios_store.dart # Interfaz PreferenciaRecordatoriosStore
        │   ├── programador_notificaciones_locales.dart # Interfaz ProgramadorNotificacionesLocales y excepciones
        │   └── gestor_permiso_notificaciones.dart # Interfaz GestorPermisoNotificaciones
        ├── data/
        │   ├── preferencia_recordatorios_shared_prefs.dart # Lectura/escritura segura en SharedPreferences
        │   ├── programador_notificaciones_nativo.dart # Adaptador flutter_local_notifications + Web/VM guards
        │   └── gestor_permiso_notificaciones_nativo.dart # Adaptador permission_handler + Web/VM guards
        ├── application/
        │   ├── providers.dart                   # Providers de store, programador y gestor de permisos
        │   └── recordatorios_controller.dart    # RecordatoriosController y reconciliación ante 001/002/ciclo de vida
        └── presentation/
            ├── recordatorios_screen.dart        # Pantalla dedicada /recordatorios
            └── widgets/
                ├── tarjeta_resumen_recordatorios.dart # Tarjeta compacta en BarrioActivoScreen
                ├── selector_anticipacion.dart   # Selector accesible de 4 opciones (15m, 30m, 1h, 2h)
                ├── tarjeta_proximo_aviso.dart   # Detalle de próximo aviso con BadgeFunda y nota referencial
                ├── tarjeta_alternativa_visual.dart # Guía visual cuando el permiso fue denegado
                └── dialogo_permiso_just_in_time.dart # Explicación previa antes del diálogo del SO

test/
├── fixtures/recordatorios_fixture.dart          # Fixtures y fakes deterministas (programador y permisos)
└── features/recordatorios/
    ├── domain/
    │   └── calculadora_avisos_recordatorio_test.dart
    ├── data/
    │   └── preferencia_recordatorios_shared_prefs_test.dart
    ├── application/
    │   └── recordatorios_controller_test.dart
    └── presentation/
        ├── recordatorios_screen_test.dart
        ├── tarjeta_resumen_recordatorios_test.dart
        └── accesibilidad_recordatorios_test.dart

integration_test/
└── recordatorios_flow_test.dart
```

**Structure Decision**: Mismo patrón modular por funcionalidad que `lib/features/barrios/`, `lib/features/horarios/` y `lib/features/guia_residuos/`, creando `lib/features/recordatorios/` con interfaces puras en `domain/` para desacoplar por completo las pruebas automatizadas de los canales nativos Android/iOS y evitar regresiones en las pruebas existentes de `001`–`003`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

*No hay violaciones de la constitución. Las tres dependencias locales nuevas (`flutter_local_notifications`, `timezone`, `permission_handler`) responden estrictamente a la capacidad nativa obligatoria del sistema operativo (Principios III, IV y VII) sin introducir servicios externos en la nube ni módulos innecesarios.*
