# Research: Recordatorios locales configurables antes de la recolección

**Feature**: `004-recordatorios-locales` | **Date**: 2026-12-03 | **Plan**: [plan.md](./plan.md)

Este documento resuelve las decisiones técnicas para implementar `004-recordatorios-locales` sobre `001-seleccion-barrio-y-base-datos`, `002-horarios-y-funda-por-barrio`, la Constitución v2.1.0 y las 5 aclaraciones de [spec.md](./spec.md).

---

## R1. Programación nativa de notificaciones locales (`flutter_local_notifications` + `timezone`)

- **Decision**: Incorporar `flutter_local_notifications: ^19.5.0` y `timezone: ^0.10.0`.
  - Inicializar el plugin al iniciar el servicio de recordatorios **sin** solicitar permisos en arranque (`requestAlertPermission: false`, `requestBadgePermission: false`, `requestSoundPermission: false` en iOS/Darwin).
  - En Android, registrar el canal `ecoruta_recordatorios_recoleccion` (`"Recordatorios de recolección"`, importancia alta) y utilizar `zonedSchedule` con `androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle` y `matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime` (en v19+ se omite el parámetro eliminado `uiLocalNotificationDateInterpretation`).
  - Evaluar todas las fechas `tz.TZDateTime` en `tz.getLocation('America/Guayaquil')` tras `tz.initializeTimeZones()`, coherente con `aHoraLoja()` en `lib/core/fecha/formato_fecha.dart` (Ecuador continental, ECT = UTC-5 todo el año sin cambio de horario).
- **Rationale**:
  - La línea `^19.5.0` de `flutter_local_notifications` es compatible con Dart `>= 3.4` / Flutter `>= 3.22` (totalmente alineada con el entorno del proyecto `Flutter 3.35.7 / Dart 3.9.2`), a diferencia de `v22+`/`v23+` que exigen Dart `>= 3.10` / Flutter `>= 3.38.1`.
  - `AndroidScheduleMode.inexactAllowWhileIdle` despierta el dispositivo incluso en modo Doze y **no requiere** declarar permisos sensibles de alarma exacta (`SCHEDULE_EXACT_ALARM` ni `USE_EXACT_ALARM`, restringidos en Android 14+ y Google Play), manteniendo consistencia honesta con el carácter estimativo referencial del paso del camión.
  - Usar explícitamente `tz.getLocation('America/Guayaquil')` evita añadir un plugin extra (`flutter_timezone`), coincide exactamente con la regla de `002` (`ECT = UTC-5`) y hace determinista el cálculo incluso si el emulador o entorno de prueba tiene otro huso horario configurado.
- **Alternatives considered**:
  - `flutter_local_notifications ^23.x`: incompatible con Dart `3.9.2` / Flutter `3.35.7`.
  - `AndroidScheduleMode.exactAllowWhileIdle`: en Android 14+ exige `SCHEDULE_EXACT_ALARM` denegado por defecto y obliga al usuario a navegar a una segunda pantalla de ajustes ("Alarmas y recordatorios") además del permiso de notificaciones.
  - Temporizadores `Timer` en memoria o `WorkManager`: un `Timer` muere al cerrar la aplicación y simular avisos internos violaría el Principio III constitucional y `FR-012`; `WorkManager` no ofrece entrega de notificaciones locales uniforme con iOS.

## R2. Permisos *just-in-time*, denegación permanente y apertura de ajustes (`permission_handler`)

- **Decision**: Incorporar `permission_handler: ^12.0.1` encapsulado tras la interfaz pura `GestorPermisoNotificaciones`, junto con una bandera local `permisoSolicitadoPreviamente` persistida en `SharedPreferences`.
  - **Solo lectura pasiva al abrir**: Al iniciar la app o abrir `"Tu barrio en Loja"` / `"Recordatorios locales"`, solo se consulta el estado vigente del permiso (`Permission.notification.status` y verificación de respaldo con `areNotificationsEnabled()` / `checkPermissions()`); nunca se llama `.request()`.
  - **Explicación previa + solicitud *just-in-time*** (`FR-008`): Únicamente cuando la persona toca `"Activar recordatorios"` o `"Reanudar/Reprogramar"` sin permiso concedido, se presenta un diálogo explicativo en español de Loja (indicando que las alertas son locales en su teléfono, sin cuentas ni ubicación) y, al pulsar `"Continuar"`, se invoca `Permission.notification.request()`.
  - **Detección de denegación permanente y revocación** (`FR-009`):
    - Si `status.isPermanentlyDenied` o `status.isRestricted`, o si en Android tras `permisoSolicitadoPreviamente == true` una nueva solicitud devuelve `isDenied` sin diálogo del sistema, se clasifica explícitamente como `EstadoPermisoNotificacion.denegadoPermanentemente`.
    - En ese estado (y ante cualquier negativa), se habilita `"Abrir ajustes del sistema"` mediante `openAppSettings()` y un botón `"Ya activé el permiso / Reintentar"`.
  - **Revalidación al regresar del segundo plano**: `RecordatoriosScreen` y la sincronización de ciclo de vida observan `AppLifecycleState.resumed` para detectar de inmediato si el usuario habilitó o revocó el permiso desde los ajustes del teléfono (`Edge Case: Permiso revocado fuera de la aplicación`).
- **Rationale**: `permission_handler: ^12.0.1` soporta Dart `>= 3.5.0` y `compileSdk 35` (mientras `13.x` exige `compileSdk 37` y `app_settings ^9.x` exige Dart `3.12`), reuniendo consulta granular (`granted`, `denied`, `permanentlyDenied`, `provisional`), solicitud y `openAppSettings()` en una sola dependencia.
- **Alternatives considered**:
  - Combinar `flutter_local_notifications` + `app_settings`: `app_settings ^9.1.0` requiere Dart `3.12` / Flutter `3.44+` y `8.x` eliminó CocoaPods; además los métodos de permiso de `flutter_local_notifications` devuelven únicamente `bool?` sin distinguir `permanentlyDenied` de forma uniforme en Android e iOS.

## R3. Configuración nativa Android/iOS y aislamiento en Flutter Web y VM de pruebas

- **Decision**:
  - **Android** (`android/app/build.gradle.kts` y `android/app/src/main/AndroidManifest.xml`):
    1. Activar `isCoreLibraryDesugaringEnabled = true` en `compileOptions` (manteniendo `JavaVersion.VERSION_11`) y agregar `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")` en `dependencies`, requisito obligatorio de `flutter_local_notifications ^19.5.0`.
    2. Añadir permisos `<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>` y `<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>`.
    3. Registrar los receptores `com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver` y `com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver` (`android:exported="false"`) dentro de `<application>` para preservar recordatorios tras reinicios del teléfono.
  - **iOS** (`ios/Runner/AppDelegate.swift` y guía para compilación en macOS):
    1. Configurar `if #available(iOS 10.0, *) { UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate }` en `AppDelegate.swift`.
    2. Mantener `IPHONEOS_DEPLOYMENT_TARGET = 13.0` (ya presente en `project.pbxproj`) y documentar en `quickstart.md` la macro `PERMISSION_NOTIFICATIONS=1` en `ios/Podfile` cuando se compile en macOS.
  - **Flutter Web (`kIsWeb`) y entornos no móviles (`flutter test` en escritorio)**:
    1. Los providers por defecto de `ProgramadorNotificacionesLocales` y `GestorPermisoNotificaciones` seleccionan el adaptador nativo únicamente cuando `!kIsWeb && (Platform.isAndroid || Platform.isIOS)`.
    2. En `kIsWeb` devuelven un adaptador explícito `PlataformaWebNoSoportada` que informa honestamente que el navegador web no admite permisos ni programación nativa en segundo plano, impidiendo mostrar falsamente `"Recordatorios activos"` (`FR-012`, `FR-016`, Principio III).
    3. En VM de escritorio (`flutter test`), usan adaptadores seguros que no lanzan `MissingPluginException`, permitiendo que las pruebas existentes de `001`/`002`/`003` pasen intactas y que las de `004` inyecten *fakes* deterministas.
- **Rationale**: Evita fallos de compilación Gradle por desugaring, asegura persistencia de alertas tras reinicio en Android e impide simulaciones engañosas en navegador web.
- **Alternatives considered**: Llamar directamente al plugin sin abstracción ni guardia `kIsWeb`; rompería pruebas de widgets existentes y haría imposible probar fallos del dispositivo (`FR-013.8`).

## R4. Cálculo puro de avisos (`CalculadoraAvisosRecordatorio`) y reconciliación atómica

- **Decision**:
  - Modelar las 4 opciones fijas aclaradas en Q5 mediante `enum AnticipacionRecordatorio { min15(15), min30(30), h1(60), h2(120) }` con `min30` como opción sugerida inicial.
  - Para cada `TurnoRecoleccion` elegible (`tieneVentanaHoraria && tieneFunda`):
    1. Calcular `minutoAvisoBruto = turno.horaInicioEstimada!.enMinutos - anticipacion.minutos`.
    2. Si `minutoAvisoBruto < 0`, ajustar cruce de medianoche (`Edge Case`): `diaAviso = ((turno.diaSemana - 2 + 7) % 7) + 1`, `minutoAviso = minutoAvisoBruto + 1440`, marcando `cruzaMedianoche = true` para aclarar en el aviso que la recolección es al día siguiente.
    3. Calcular el próximo instante futuro en hora oficial de Loja (`aHoraLoja(reloj.ahora())`): buscar la ocurrencia semanal más próxima cuya marca temporal sea estrictamente posterior a `ahoraLoja + 1 minuto`, de modo que si la hora de aviso de hoy ya transcurrió (`Edge Case`), avance automáticamente a la siguiente ocurrencia futura válida (próximo turno semanal o la semana próxima).
    4. Generar un ID entero positivo de 31 bits determinista (hash FNV-1a de `barrioId | diaSemana | horaInicio | horaFin | nombreFunda`) diferenciando múltiples turnos del mismo día.
  - **Reconciliación unificada (`Q2`, `Q3`, `FR-007`)**:
    - Como la configuración aplica de manera unificada a todo el barrio activo (`Q2`), toda operación de reconciliación o cambio de estado (`activar`, `cambiarAnticipacion`, `reanudar`, `reconciliarCambioBarrio`, `reconciliarCambioHorario`, `pausar`, `cancelar`) serializa las llamadas en cola secuencial (`_operacionEnCurso`) evitando condiciones de carrera ante toques rápidos.
    - Cuando corresponda limpiar o reemplazar alertas, ejecuta `cancelarTodas()` en el programador nativo y, si el estado resultante es activo con permiso concedido y turnos programables, programa el conjunto completo de `TurnoProgramable` del barrio actual.
    - Si el programador del dispositivo falla al programar o cancelar (`PlatformException` u otro error real), no marca el estado como `"Activos"` ni `"Cancelados"`, sino que emite `EstadoRecordatoriosErrorDispositivo` manteniendo intacta la trazabilidad y ofreciendo `"Reintentar"`.
- **Rationale**: `cancelarTodas()` seguido de programación del conjunto vigente del barrio activo elimina el riesgo de notificaciones huérfanas tras cambio de barrio (`Q3`), modificación de turnos en Firestore o corrupción de preferencias.
- **Alternatives considered**: Difusión incremental ID por ID manteniendo un mapa histórico; agrega complejidad innecesaria (YAGNI) y riesgo de desincronización si cambian las horas de un turno existente.

## R5. Verificabilidad estricta (`001`/`002`), caché/vencidos (`Q4`) y tolerancia a datos corruptos

- **Decision**:
  - Regla de elegibilidad combinando `EstadoBarrioActivo` (`001`) y `EstadoHorarioBarrio` (`002`):
    - **Sin barrio activo (`FR-013.1`)**:
      - `BarrioSinSeleccion` o `BarrioYaNoVigente` → cancelar de inmediato alertas previas pendientes (`cancelarTodas()`, para no mantener avisos de un barrio retirado) y mostrar `"Sin barrio activo"` con acceso a selección de barrio.
      - `BarrioNoVerificable` (fallo temporal de red o *timeout* de 10 s sin caché en `001`) → mostrar aviso honesto de verificación fallida con `"Reintentar"` y `"Elegir barrio"` **sin** cancelar destructivamente alertas locales ya confirmadas previamente.
      - En `BarrioResolviendo` o `HorarioCargando`, mostrar estado de carga sin cancelar ni sobrescribir preferencias.
    - **Sin horarios programables (`FR-013.2`) vs. calendario mixto (`FR-002`, `Edge Case`)**:
      - Bloquear completamente (y cancelar alertas previas si había) cuando ocurra: `HorarioSinPublicar`, `barrio.fiabilidad` ∈ `{noConfirmado, incompleto}`, `horario.estadoConfirmacion != confirmado`, falta de `fuente` o `actualizadoEl` válido, o cuando ningún turno tenga ventana horaria estimada confirmada y funda (`turnosProgramables.isEmpty`).
      - Si el barrio está confirmado (con `fuente`/`actualizadoEl`), el horario está `confirmado` (con `fuente`/`actualizadoEl`) y contiene **al menos un turno programable** junto con otro(s) turno(s) sin ventana horaria o funda confirmada (**calendario mixto**): programar **únicamente** los turnos válidos completos, excluir explícitamente los turnos incompletos (`turnosExcluidos`) sin inventar horas y mostrar advertencia visible (`"Información incompleta o sin confirmar"` + detalle de turnos excluidos).
    - **Error de consulta o sin conexión sin caché en `002`**: mostrar estado honesto con botón `"Reintentar"` sin inventar horarios ni cancelar destructivamente alertas ya confirmadas mientras no exista un cambio confirmado del calendario.
    - **Programable con o sin advertencia (`Q4`, `FR-011`)**: si `barrio.fiabilidad` ∈ `{vigente, vencido}` y el horario confirmado cumple los requisitos anteriores con al menos un `TurnoProgramable`:
      - Se permite activar, reprogramar y mantener recordatorios.
      - Si `barrio.origen == OrigenDato.cache` o `horario.origen == OrigenDato.cache` o `barrio.fiabilidad == Fiabilidad.vencido` (> 90 días) o `horario.fiabilidad == Fiabilidad.vencido` (> 30 días), se expone explícitamente la bandera `requiereAdvertenciaDatos` en pantalla (indicador `"Datos guardados sin conexión"` y/o `"Información vencida: puede haber cambiado"`, fuente oficial, fecha original y botón `"Reintentar"`).
  - **Preferencias locales corruptas**: En `PreferenciaRecordatoriosSharedPrefs.leer()`, cualquier JSON inválido, tipo inesperado, `barrioId` vacío o `minutosAnticipacion` fuera de `{15, 30, 60, 120}` descarta la preferencia corrupta y retorna `null` (`Sin recordatorios configurados`), cancelando cualquier alerta huérfana pendiente al reconciliar.
- **Rationale**: Mantiene paridad absoluta con `evaluarFiabilidad` (`001`) y `evaluarFiabilidadHorario` (`002`) y cumple todas las aclaraciones `Q2`–`Q5`.
- **Alternatives considered**: Bloquear programación cuando `origen == cache` o `vencido`; descartado explícitamente en aclaración Q4.

## R6. Integración de UI (`Q1`) sin regresión en pruebas existentes de `001`/`002`/`003`

- **Decision**:
  - Añadir ruta `EcoRutaApp.rutaRecordatorios = '/recordatorios'` en `lib/app.dart` hacia `RecordatoriosScreen`.
  - Incrustar `TarjetaResumenRecordatorios` en `BarrioActivoScreen` (`_VistaBarrioConfirmado` debajo de `SeccionHorariosBarrio` y antes de `boton_cambiar_barrio`), y añadir una tarjeta/botón compacto de acceso en estados sin barrio activo o no vigente (`BarrioSinSeleccion`, `BarrioYaNoVigente`, `BarrioNoVerificable`) sin emitir `texto_fuente_barrio` ni `texto_actualizado_barrio` cuando no hay barrio confirmado (preservando `barrio_activo_screen_test.dart`).
  - Conservar `Key('boton_funciones_deshabilitado')` en `SeleccionBarrioScreen` (`001 FR-002a`).
- **Rationale**: Cumple exactamente Q1 (tarjeta resumen compacta en `"Tu barrio en Loja"` + pantalla dedicada `"Recordatorios locales"`), respeta todos los contratos visuales de `001`/`002`/`003` y garantiza legibilidad sin desbordamientos en `320×640` con `textScaler: 2.0`.
- **Alternatives considered**: Renderizar toda la configuración de anticipación, explicación de permisos, lista de alertas y botones dentro de `BarrioActivoScreen`; descartado en Q1.
