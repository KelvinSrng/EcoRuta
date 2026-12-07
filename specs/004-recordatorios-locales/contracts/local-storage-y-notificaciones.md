# Contrato de almacenamiento local, permisos y notificaciones locales del sistema operativo

**Feature**: `004-recordatorios-locales` | **Scope**: 100 % local en el dispositivo (Android e iOS)

> Este módulo NO añade colecciones, lecturas ni escrituras en Cloud Firestore ni utiliza Firebase Cloud Messaging (FCM) o Cloud Functions. Reutiliza en modo solo lectura `/barrios` (`001`) y `/horarios_barrio` (`002`).

---

## 1. Esquema de persistencia local (`SharedPreferences`)

- **Clave única**: `ecoruta.recordatorios_locales.v1`
- **Formato JSON**:

```json
{
  "estado": "activo",
  "minutosAnticipacion": 30,
  "barrioIdVinculado": "san-sebastian",
  "actualizadoEl": "2026-12-03T15:00:00.000Z",
  "permisoSolicitadoPreviamente": true
}
```

### Reglas de lectura y corrupción segura

1. Si la clave no existe o está vacía → retorna configuración inicial (`sinConfigurar`, anticipación sugerida `30`, `permisoSolicitadoPreviamente: false`).
2. Si el JSON está malformado, faltan tipos válidos, `minutosAnticipacion` ∉ `{15, 30, 60, 120}`, `estado` ∉ `{"sin_configurar", "activo", "pausado"}`, `actualizadoEl` es inválido o (`estado != "sin_configurar"` y `barrioIdVinculado` es nulo/vacío):
   - Eliminar la clave corrupta de forma segura (`prefs.remove(...)`) y devolver `null` / estado limpio `"Sin recordatorios configurados"` sin lanzar excepción ni cerrar la app.
3. Al ejecutar `"Cancelar definitivamente"` (`cancelarRecordatorios()`), persistir `estado: "sin_configurar"` con `barrioIdVinculado: null` **conservando** el valor de `permisoSolicitadoPreviamente` (sin borrar la clave completa), para no perder la detección de denegación permanente en Android al reintentar más adelante.
4. No almacenar dirección domiciliaria, coordenadas GPS, nombre personal, correo ni identificadores de cuenta.

---

## 2. Contrato del programador de notificaciones locales (`ProgramadorNotificacionesLocales`)

### Interfaz en dominio

```dart
abstract interface class ProgramadorNotificacionesLocales {
  Future<void> inicializar();
  Future<void> programarSemanal({
    required TurnoProgramable turno,
    required String nombreBarrio,
    required AnticipacionRecordatorio anticipacion,
    required bool datosConAdvertencia,
  });
  Future<void> cancelarTodas();
  Future<int> contarPendientes();
}
```

### Implementación nativa (`flutter_local_notifications ^19.5.0` + `timezone ^0.10.0`)

- **Inicialización sin pedir permisos**:
  - Android: `AndroidInitializationSettings('@mipmap/ic_launcher')`.
  - iOS (`DarwinInitializationSettings`): `requestAlertPermission: false`, `requestBadgePermission: false`, `requestSoundPermission: false`.
- **Canal Android**:
  - `id`: `"ecoruta_recordatorios_recoleccion"`
  - `name`: `"Recordatorios de recolección"`
  - `description`: `"Avisos locales previos a la ventana horaria estimada de recolección en tu barrio de Loja."`
  - `importance`: `Importance.high`, `priority`: `Priority.high`.
- **Modo de programación**:
  - Zona horaria fija de Loja: `tz.getLocation('America/Guayaquil')` (`UTC-5`, sin cambio de horario).
  - `zonedSchedule(...)` con `androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle` y `matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime`.
  - Sin exigir `SCHEDULE_EXACT_ALARM` ni `USE_EXACT_ALARM` en el manifiesto.
- **Contenido obligatorio del aviso (honestidad de estimación)**:
  - **Título**: `"Recolección pronto en {nombreBarrio}"` (o `"Mañana recolección en {nombreBarrio}"` cuando `cruzaMedianoche == true`).
  - **Cuerpo**: `"Prepara tu {nombreFunda}. Ventana horaria estimada (referencial): {horaInicio} – {horaFin}."` (añadiendo `" Datos guardados/vencidos: verifica si hubo cambios."` cuando `datosConAdvertencia == true`).
- **Aislamiento en Web / VM de pruebas**:
  - Cuando `kIsWeb == true`, lanzar o devolver rechazo explícito de plataforma no soportada (`ExcepcionPlataformaNoSoportada`) antes de marcar cualquier estado como activo (`FR-012`, `FR-016`).
  - En pruebas unitarias/widgets/integración automatizadas se inyecta un *fake* determinista que registra llamadas reales a `programarSemanal`, `cancelarTodas` y simula fallos de dispositivo (`PlatformException`).

---

## 3. Contrato de permisos *just-in-time* (`GestorPermisoNotificaciones`)

```dart
abstract interface class GestorPermisoNotificaciones {
  Future<EstadoPermisoNotificacion> consultarEstado({
    required bool solicitadoPreviamente,
  });
  Future<EstadoPermisoNotificacion> solicitarJustInTime({
    required bool solicitadoPreviamente,
  });
  Future<bool> abrirAjustesSistema();
}
```

### Reglas estrictas

1. `consultarEstado()` nunca muestra diálogos nativos del sistema operativo; solo lee el estado actual.
2. `solicitarJustInTime()` únicamente se ejecuta después de que el usuario confirme el diálogo explicativo en español de Loja al tocar `"Activar recordatorios"` o `"Reanudar"` / `"Reprogramar"`.
3. Tras solicitar el permiso, se persiste `permisoSolicitadoPreviamente = true` en `SharedPreferences` para detectar denegación permanente en ejecuciones futuras cuando Android devuelva `denied` sin diálogo.
4. `abrirAjustesSistema()` invoca `openAppSettings()` de `permission_handler` cuando el usuario pulsa `"Abrir ajustes del sistema"` en el estado `"Permiso no concedido"`, y al volver a `AppLifecycleState.resumed` la app ejecuta `consultarEstado()` y reconcilia automáticamente si el permiso fue concedido o revocado.
