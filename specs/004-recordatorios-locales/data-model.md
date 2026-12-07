# Data Model: Recordatorios locales configurables antes de la recolección

**Feature**: `004-recordatorios-locales` | **Date**: 2026-12-03 | **Plan**: [plan.md](./plan.md) | **Research**: [research.md](./research.md)

Reutiliza `Barrio`, `BarrioConsultado`, `EstadoBarrioActivo`, `EstadoConfirmacion`, `Fiabilidad`, `OrigenDato` y `TipoError` de `001-seleccion-barrio-y-base-datos`, así como `HorarioBarrio`, `HorarioConsultado`, `TurnoRecoleccion`, `HoraMinuto` y `EstadoHorarioBarrio` de `002-horarios-y-funda-por-barrio`.

## Visión general

```mermaid
classDiagram
    class AnticipacionRecordatorio {
      <<enumeration>>
      min15
      min30
      h1
      h2
    }
    class EstadoConfiguracionLocal {
      <<enumeration>>
      sinConfigurar
      activo
      pausado
    }
    class ConfiguracionRecordatorios {
      +EstadoConfiguracionLocal estado
      +AnticipacionRecordatorio anticipacion
      +String? barrioIdVinculado
      +DateTime actualizadoEl
      +bool permisoSolicitadoPreviamente
    }
    class TurnoProgramable {
      +int notificacionId
      +int diaSemanaRecoleccion
      +HoraMinuto horaInicioEstimada
      +HoraMinuto horaFinEstimada
      +String nombreFunda
      +String? claveColorFunda
      +int diaSemanaAviso
      +HoraMinuto horaAviso
      +bool cruzaMedianoche
      +DateTime proximoDisparoLoja
    }
    class AdvertenciaDatosRecordatorio {
      +bool desdeCache
      +bool horarioVencido
      +bool barrioVencido
      +String? fuenteOficial
      +DateTime? actualizadoEl
    }
    class EstadoRecordatorios {
      <<sealed>>
    }
    ConfiguracionRecordatorios --> AnticipacionRecordatorio
    ConfiguracionRecordatorios --> EstadoConfiguracionLocal
    EstadoRecordatorios --> TurnoProgramable : proyecta 0..n
    EstadoRecordatorios --> AdvertenciaDatosRecordatorio : advierte cuando aplica
```

---

## 1. Enumeraciones base y configuración local (`ConfiguracionRecordatorios`)

### `AnticipacionRecordatorio` (aclaración Q5)

| Valor enum | Minutos (`minutos`) | Etiqueta UI (español Loja) | Nota |
|------------|---------------------|----------------------------|------|
| `min15` | `15` | `"15 minutos antes"` | — |
| `min30` | `30` | `"30 minutos antes"` | Valor sugerido inicial por defecto |
| `h1` | `60` | `"1 hora antes"` | — |
| `h2` | `120` | `"2 horas antes"` | — |

### `EstadoConfiguracionLocal`

| Valor | Significado en dispositivo | ¿Hay alertas en el SO? |
|-------|----------------------------|------------------------|
| `sinConfigurar` | Nunca activado o cancelado definitivamente (`FR-006.4`) | No |
| `activo` | El usuario activó recordatorios y espera alertas locales programadas | Sí (si barrio/horario son programables y hay permiso) |
| `pausado` | Pausado temporalmente conservando `anticipacion` y `barrioIdVinculado` (`FR-006.2`) | No |

### `ConfiguracionRecordatorios` (persistida únicamente en `SharedPreferences`)

| Campo | Tipo Dart | Obligatorio | Reglas de validación / corrupción segura |
|-------|-----------|-------------|------------------------------------------|
| `estado` | `EstadoConfiguracionLocal` | Sí | Solo `"sin_configurar"`, `"activo"`, `"pausado"`; cualquier otro valor invalida el registro |
| `anticipacion` | `AnticipacionRecordatorio` | Sí | Solo `15`, `30`, `60`, `120`; cualquier otro entero invalida el registro |
| `barrioIdVinculado` | `String?` | Condicional | Obligatorio no vacío cuando `estado != sinConfigurar`; si falta en `activo`/`pausado`, descartar preferencia corrupta |
| `actualizadoEl` | `DateTime` | Sí | Marca temporal UTC válida; si falla el parseo ISO-8601, descartar preferencia corrupta |
| `permisoSolicitadoPreviamente` | `bool` | Sí (default `false`) | Bandera local para distinguir primera solicitud vs. denegación permanente en Android |

---

## 2. Permisos del sistema operativo (`EstadoPermisoNotificacion`)

| Valor | Cuándo ocurre | Acceso a ajustes | Permite programar en SO |
|-------|---------------|------------------|-------------------------|
| `concedido` | Permiso de notificaciones autorizado (`granted` / `provisional`) | No requerido | Sí |
| `noSolicitado` | Aún no se ha solicitado permiso en este dispositivo | Opcional | No (dispara explicación + solicitud *just-in-time*) |
| `denegado` | Usuario rechazó el permiso pero el sistema aún permite solicitarlo | Sí (opcional) | No (muestra alternativa visual + opción de reintentar/ajustes) |
| `denegadoPermanentemente` | Usuario bloqueó el permiso o lo revocó permanentemente | Sí (`openAppSettings()`) | No (muestra alternativa visual + botón directo a ajustes) |
| `noSoportadoPlataforma` | Ejecución en navegador web (`kIsWeb`) sin capacidades nativas | No | No (prohibido simular o marcar como activo) |

---

## 3. Turnos programables (`TurnoProgramable`) y cálculo en hora de Loja (`ECT = UTC-5`)

### `TurnoProgramable`

| Campo | Tipo Dart | Origen | Regla |
|-------|-----------|--------|-------|
| `notificacionId` | `int` | Derivado (FNV-1a 31 bits positivo) | Determinista por `(barrioId, diaSemanaRecoleccion, horaInicioEstimada, horaFinEstimada, nombreFunda)` |
| `diaSemanaRecoleccion` | `int` (`1..7`) | `TurnoRecoleccion.diaSemana` | Día oficial de recolección (`1` = lunes .. `7` = domingo) |
| `horaInicioEstimada` | `HoraMinuto` | `TurnoRecoleccion.horaInicioEstimada!` | Obligatorio; si es nulo el turno queda excluido |
| `horaFinEstimada` | `HoraMinuto` | `TurnoRecoleccion.horaFinEstimada!` | Obligatorio para ventana estimada referencial |
| `nombreFunda` | `String` | `TurnoRecoleccion.nombreFunda!` | Nombre oficial publicado |
| `claveColorFunda` | `String?` | `TurnoRecoleccion.claveColorFunda` | Para `BadgeFunda` (icono + texto + color) |
| `diaSemanaAviso` | `int` (`1..7`) | Calculado | Si `horaInicio.enMinutos - anticipacion.minutos < 0`, retrocede 1 día (`cruzaMedianoche = true`) |
| `horaAviso` | `HoraMinuto` | Calculado | `(horaInicio.enMinutos - anticipacion.minutos) mod 1440` |
| `cruzaMedianoche` | `bool` | Calculado | `true` cuando el aviso ocurre la noche anterior al día de recolección |
| `proximoDisparoLoja` | `DateTime` | Calculado con `Reloj` en `ECT` | Ocurrencia semanal más cercana estrictamente mayor a `ahoraLoja + 1 min` |

### `AdvertenciaDatosRecordatorio` (aclaración Q4, `FR-002` y `FR-011`)

- `bool get requiereAdvertencia`: `desdeCache || horarioVencido || barrioVencido || cantidadTurnosExcluidos > 0`.
- `bool desdeCache`: `barrio.origen == OrigenDato.cache || horario.origen == OrigenDato.cache`.
- `bool horarioVencido`: `horario.fiabilidad == Fiabilidad.vencido` (> 30 días desde `actualizadoEl`).
- `bool barrioVencido`: `barrio.fiabilidad == Fiabilidad.vencido` (> 90 días desde `actualizadoEl`).
- `int cantidadTurnosExcluidos`: número de turnos del horario confirmado que carecen de ventana horaria estimada o funda confirmada (excluidos sin inventar horas cuando existen otros turnos válidos).
- `String? fuenteOficial`: `horario.horario.fuente ?? barrio.barrio.fuente`.
- `DateTime? actualizadoEl`: `horario.horario.actualizadoEl ?? barrio.barrio.actualizadoEl`.

---

## 4. `EstadoRecordatorios` (clase sellada) y transiciones

### Motivos cuando no hay horarios programables (`MotivoSinHorariosProgramables`)

- `sinCalendarioPublicado` (`HorarioSinPublicar`)
- `barrioNoConfirmado` (`barrio.fiabilidad == Fiabilidad.noConfirmado`)
- `barrioIncompleto` (`barrio.fiabilidad == Fiabilidad.incompleto`)
- `horarioNoConfirmado` (`horario.horario.estadoConfirmacion != EstadoConfirmacion.confirmado`)
- `horarioIncompleto` (falta `fuente` o `actualizadoEl` válido en el horario confirmado, o fecha futura > 1 día)
- `sinTurnosConVentana` (ningún turno del horario confirmado tiene ventana horaria estimada y funda)
- `sinConexionSinDatos` (`HorarioSinConexionSinDatos`)
- `errorConsultaHorario` (`HorarioError`)

### Subclases selladas de `EstadoRecordatorios`

| Subclase | Corresponde a estado UI (`FR-013`) | Propiedades principales | Acciones disponibles |
|----------|------------------------------------|-------------------------|----------------------|
| `RecordatoriosCargando` | Cargando / verificando | `String? mensaje` | — (`liveRegion`) |
| `RecordatoriosSinBarrioActivo` | 1. Sin barrio activo | `MotivoSinBarrio motivo` (`sinSeleccion`, `yaNoVigente` —cancela alertas previas—, `noVerificable` —conserva alertas confirmadas previas hasta reintentar—), `String? nombreRespaldo` | `"Elegir barrio"` / `"Reintentar"` |
| `RecordatoriosSinHorariosProgramables` | 2. Sin horarios programables | `BarrioConsultado barrio`, `MotivoSinHorariosProgramables motivo`, `TipoError? tipoError`, `String? fuente`, `DateTime? actualizadoEl` | `"Reintentar"` / `"Cambiar barrio"` |
| `RecordatoriosPermisoNoConcedido` | 3. Permiso no concedido / denegado (y alternativa visual) | `BarrioConsultado barrio`, `HorarioConsultado horario`, `EstadoPermisoNotificacion permiso`, `AnticipacionRecordatorio anticipacion`, `List<TurnoProgramable> avisosVisuales`, `AdvertenciaDatosRecordatorio advertencia` | `"Activar permiso"` (si no permanente) / `"Abrir ajustes del sistema"` / `"Reintentar"` / cambiar anticipación visual |
| `RecordatoriosSinConfigurar` | 4. Sin recordatorios configurados (incluye estado caché/vencido si aplica) | `BarrioConsultado barrio`, `HorarioConsultado horario`, `AnticipacionRecordatorio anticipacionSugerida`, `List<TurnoProgramable> avisosPreview`, `AdvertenciaDatosRecordatorio advertencia` | Elegir anticipación / `"Activar recordatorios"` / `"Reintentar"` (si caché/vencido) |
| `RecordatoriosActivos` | 5. Recordatorios activos (incluye estado caché/vencido si aplica) | `BarrioConsultado barrio`, `HorarioConsultado horario`, `AnticipacionRecordatorio anticipacion`, `List<TurnoProgramable> avisosProgramados`, `TurnoProgramable proximoAviso`, `AdvertenciaDatosRecordatorio advertencia`, `String? avisoReconciliacion` | Cambiar anticipación / `"Pausar"` / `"Reprogramar"` / `"Cancelar"` / `"Reintentar"` (si caché/vencido) |
| `RecordatoriosPausados` | 6. Recordatorios pausados (incluye estado caché/vencido si aplica) | `BarrioConsultado barrio`, `HorarioConsultado horario`, `AnticipacionRecordatorio anticipacion`, `List<TurnoProgramable> avisosPreview`, `AdvertenciaDatosRecordatorio advertencia` | `"Reanudar"` / Cambiar anticipación / `"Cancelar"` / `"Reintentar"` (si caché/vencido) |
| `RecordatoriosErrorDispositivo` | 8. Error del dispositivo al programar / cancelar | `TipoOperacionRecordatorio operacion` (`programar`, `reprogramar`, `pausar`, `cancelar`), `String detalle`, `BarrioConsultado? barrio`, `HorarioConsultado? horario`, `AnticipacionRecordatorio anticipacion`, `AdvertenciaDatosRecordatorio? advertencia` | `"Reintentar"` / `"Pausar"` / `"Cancelar"` |

### Diagrama de transiciones principales

```mermaid
stateDiagram-v2
    [*] --> RecordatoriosCargando
    RecordatoriosCargando --> RecordatoriosSinBarrioActivo : sin barrio / ya no vigente
    RecordatoriosCargando --> RecordatoriosSinHorariosProgramables : sin publicar / noConfirmado / incompleto
    RecordatoriosCargando --> RecordatoriosSinConfigurar : programable y sin preferencia
    RecordatoriosCargando --> RecordatoriosActivos : programable + config activa + permiso OK + SO OK
    RecordatoriosCargando --> RecordatoriosPausados : programable + config pausada
    RecordatoriosCargando --> RecordatoriosPermisoNoConcedido : config activa o intento sin permiso

    RecordatoriosSinConfigurar --> RecordatoriosPermisoNoConcedido : permiso denegado / web
    RecordatoriosSinConfigurar --> RecordatoriosActivos : permiso OK + SO programado
    RecordatoriosSinConfigurar --> RecordatoriosErrorDispositivo : fallo SO al programar

    RecordatoriosPermisoNoConcedido --> RecordatoriosActivos : concede permiso en ajuste/reintento + SO OK
    RecordatoriosPermisoNoConcedido --> RecordatoriosErrorDispositivo : permiso OK pero falla SO

    RecordatoriosActivos --> RecordatoriosPausados : Pausar (cancelAll SO OK)
    RecordatoriosActivos --> RecordatoriosSinConfigurar : Cancelar (cancelAll SO OK)
    RecordatoriosActivos --> RecordatoriosErrorDispositivo : falla SO al cambiar anticipación / pausar / cancelar
    RecordatoriosActivos --> RecordatoriosSinHorariosProgramables : horario cambia a noConfirmado / incompleto
    RecordatoriosActivos --> RecordatoriosSinBarrioActivo : barrio retirado del catálogo (cancelAll)

    RecordatoriosPausados --> RecordatoriosActivos : Reanudar (permiso OK + SO OK)
    RecordatoriosPausados --> RecordatoriosPermisoNoConcedido : Reanudar sin permiso
    RecordatoriosPausados --> RecordatoriosSinConfigurar : Cancelar

    RecordatoriosErrorDispositivo --> RecordatoriosActivos : Reintentar programar OK
    RecordatoriosErrorDispositivo --> RecordatoriosSinConfigurar : Reintentar cancelar OK
```
