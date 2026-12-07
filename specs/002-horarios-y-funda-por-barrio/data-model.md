# Data Model: Consulta de horarios y tipo de funda por barrio

**Feature**: `002-horarios-y-funda-por-barrio` | **Date**: 2026-11-26 | **Plan**: [plan.md](./plan.md) | **Research**: [research.md](./research.md)

Reutiliza `EstadoConfirmacion`, `OrigenDato` (`servidor`, `cache`) y `Fiabilidad` (`incompleto`, `noConfirmado`, `vencido`, `vigente`) definidos en `001-seleccion-barrio-y-base-datos`.

## Visión general

```mermaid
classDiagram
    class HorarioBarrio {
      +String barrioId
      +List~TurnoRecoleccion~ turnos
      +EstadoConfirmacion estadoConfirmacion
      +String? fuente
      +DateTime? actualizadoEl
      +bool activo
    }
    class TurnoRecoleccion {
      +int diaSemana
      +HoraMinuto? horaInicioEstimada
      +HoraMinuto? horaFinEstimada
      +String? nombreFunda
      +String? claveColorFunda
      +String? nota
    }
    class HorarioConsultado {
      +HorarioBarrio horario
      +OrigenDato origen
      +Fiabilidad fiabilidad
      +ProximaRecoleccion? proxima
      +List~TurnoConEstado~ turnosOrdenados
    }
    class EstadoHorarioBarrio {
      <<sealed>>
    }
    HorarioBarrio --> TurnoRecoleccion : contiene 0..n
    HorarioConsultado --> HorarioBarrio
    EstadoHorarioBarrio --> HorarioConsultado
```

---

## 1. `HoraMinuto` y `TurnoRecoleccion`

### `HoraMinuto` (valor inmutable)

| Campo | Tipo Dart | Validación | Formato visible |
|-------|-----------|------------|-----------------|
| `hora` | `int` | `0 <= hora <= 23` | `"HH:mm"` (ej. `"07:30"`) |
| `minuto` | `int` | `0 <= minuto <= 59` | — |

### `TurnoRecoleccion` (entidad de dominio)

| Campo | Tipo Dart | Obligatorio | Origen Firestore | Reglas de validación |
|-------|-----------|-------------|------------------|----------------------|
| `diaSemana` | `int` | Sí | `diaSemana` | `1` (lunes) a `7` (domingo). Si falta o está fuera de `1..7`, el turno se **descarta** |
| `horaInicioEstimada` | `HoraMinuto?` | No | `horaInicio` (`"HH:mm"`) | Opcional. Si falta o tiene formato inválido (o si falta `horaFin`), la ventana horaria completa pasa a no disponible (`incompleto` en fiabilidad global) |
| `horaFinEstimada` | `HoraMinuto?` | No | `horaFin` (`"HH:mm"`) | Opcional. Si falta cualquiera de los dos extremos, o si `horaFin < horaInicio`, se descartan ambas horas y el turno se trata sin ventana horaria |
| `nombreFunda` | `String?` | No | `nombreFunda` | Texto oficial exacto del municipio. Si es nulo o vacío, se muestra `"Funda pendiente de confirmación"` y la fiabilidad es `incompleto` |
| `claveColorFunda` | `String?` | No | `claveColorFunda` | `"verde"`, `"azul"`, `"negra"`, `"blanca"`, `"gris"` o nulo/desconocido (respaldo neutro) |
| `nota` | `String?` | No | `nota` | Nota operativa opcional; solo se muestra si no está vacía |

## 2. `HorarioBarrio` (entidad de dominio)

| Campo | Tipo Dart | Obligatorio | Origen Firestore | Reglas de validación |
|-------|-----------|-------------|------------------|----------------------|
| `barrioId` | `String` | Sí | ID del documento (`horarios_barrio/{barrioId}`) | Debe coincidir con el `Barrio.id` seleccionado en `001` |
| `turnos` | `List<TurnoRecoleccion>` | Sí | `turnos` | Turnos válidos ordenados cronológicamente por `(diaSemana, horaInicioEstimada)` |
| `estadoConfirmacion` | `EstadoConfirmacion` | Sí | `estadoConfirmacion` | `"confirmado"` → `confirmado`; otro/ausente → `noConfirmado` |
| `fuente` | `String?` | Sí para `vigente` | `fuente` | Si falta o está vacía, fiabilidad `incompleto` |
| `actualizadoEl` | `DateTime?` | Sí para `vigente` | `actualizadoEl` (`Timestamp`) | Si falta o está >1 día en el futuro, fiabilidad `incompleto` |
| `activo` | `bool` | Sí | `activo` | Si es `false`, el documento se trata como `HorarioSinPublicar` |

## 3. `evaluarFiabilidadHorario(horario, ahoraUtc)`

Orden de prioridad estricto:

| Prioridad | Valor `Fiabilidad` | Condición |
|-----------|--------------------|-----------|
| 1 | `incompleto` | Falta `fuente` o `actualizadoEl`, `actualizadoEl` > `ahora + 1 día`, `turnos.isEmpty`, o algún turno carece de `nombreFunda` o de ventana horaria (`horaInicioEstimada == null \|\| horaFinEstimada == null`) |
| 2 | `noConfirmado` | `estadoConfirmacion != EstadoConfirmacion.confirmado` |
| 3 | `vencido` | `ahoraUtc.difference(actualizadoEl) > Duration(days: 30)` |
| 4 | `vigente` | Ninguna de las anteriores |

## 4. `ProximaRecoleccion` y `TurnoConEstado`

- **`TurnoConEstado`**: combina `TurnoRecoleccion turno`, `bool esHoy`, `bool concluidoHoy` (`true` cuando `esHoy` y `horaFinEstimada != null` y `minutosActualesLoja > horaFinEstimada.enMinutos`).
- **`ProximaRecoleccion`**:
  - `TurnoRecoleccion turno`
  - `int diasRestantes` (`0` = `"Hoy"`, `1` = `"Mañana"`, `2..7` = día de la semana correspondiente)
  - `String etiquetaDia` (`"Hoy"`, `"Mañana"`, `"Próximo lunes"`, etc.)
- **Regla de cálculo en hora de Loja (ECT = `UTC - 5 h`)**:
  - Se evalúa `ahoraLoja = ahoraUtc.toUtc().subtract(const Duration(hours: 5))`.
  - Si existen turnos hoy (`diaSemana == ahoraLoja.weekday`):
    - Los turnos con `horaFinEstimada == null` o `minutosActualesLoja <= horaFinEstimada.enMinutos` son elegibles para `"Hoy"`.
    - Si todos los turnos de hoy ya pasaron su `horaFinEstimada`, se marcan `concluidoHoy = true` y `"Próxima recolección"` toma el siguiente turno futuro en los próximos `1..7` días.

## 5. `EstadoHorarioBarrio` (clase sellada)

| Estado | Datos | Cuándo ocurre | Acción principal |
|--------|-------|---------------|------------------|
| `HorarioCargando` | — | Consulta en curso (máximo 10 s) | — (`liveRegion`) |
| `HorarioDisponible` | `HorarioConsultado horario` | Documento encontrado (`activo == true`) con ≥1 turno válido desde servidor o caché | Reintentar (si `origen == cache`) |
| `HorarioSinPublicar` | `String barrioId` | El documento no existe, `activo == false` o no tiene turnos válidos tras consultar al servidor | Reintentar / Cambiar barrio |
| `HorarioSinConexionSinDatos` | `String barrioId` | Error `unavailable` y caché vacía | Reintentar |
| `HorarioError` | `String barrioId`, `TipoError tipo` | `tiempoAgotado` (10 s) u otro error de servicio sin caché | Reintentar |

### Transiciones al cambiar de barrio (`FR-004`, `FR-010`)

```mermaid
stateDiagram-v2
    [*] --> HorarioCargando : barrioActivo = Activo(id)
    HorarioCargando --> HorarioDisponible : doc activo con turnos (servidor o caché)
    HorarioCargando --> HorarioSinPublicar : doc ausente, inactivo o 0 turnos en servidor
    HorarioCargando --> HorarioSinConexionSinDatos : unavailable y caché vacía
    HorarioCargando --> HorarioError : timeout 10 s / error y caché vacía
    HorarioDisponible --> HorarioCargando : cambio de barrioId o Reintentar
    HorarioSinPublicar --> HorarioCargando : cambio de barrioId o Reintentar
    HorarioSinConexionSinDatos --> HorarioCargando : cambio de barrioId o Reintentar
    HorarioError --> HorarioCargando : cambio de barrioId o Reintentar
```
