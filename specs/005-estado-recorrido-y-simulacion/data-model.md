# Data Model: Estado del recorrido del camión recolector y modo de simulación

**Feature**: `005-estado-recorrido-y-simulacion` | **Date**: 2026-12-03 | **Spec**: [spec.md](./spec.md)

Este documento define las entidades de dominio en Dart con *sound null safety* y separación estricta en tiempo de compilación entre **información municipal oficial / caché / estimaciones** y **datos de simulación / demostración** (`FR-005`, `FR-011`, Constitución II, III y VII).

---

## 1. Jerarquía 1: Estado Oficial del Recorrido (solo lectura municipal + caché)

Ubicación: `lib/features/recorrido/domain/`

> **Regla de compilación**: Ninguna clase ni enum de esta jerarquía importa, referencia o acepta tipos de `simulacion_recorrido.dart` o `fuente_simulacion_demo.dart`.

### 1.1 `EstadoOperativoRecorrido` (enum)

| Valor | Clave en Firestore | Significado ciudadano (español de Loja) |
|-------|--------------------|----------------------------------------|
| `proximoAIniciar` | `"proximo_a_iniciar"` | Próximo a iniciar recorrido |
| `enRecorrido` | `"en_recorrido"` | Camión recolector en recorrido por el sector |
| `completado` | `"completado"` | Recorrido del turno completado |
| `conNovedad` | `"con_novedad"` | Con novedad o suspensión operativa reportada |
| `sinSeguimientoEnVivo` | `"sin_seguimiento_en_vivo"` | Publicación explícita de ausencia de seguimiento en vivo |

- Un valor desconocido o ausente en Firestore se mapea a `null`, haciendo que `evaluarFiabilidadRecorrido` retorne `Fiabilidad.incompleto`.

### 1.2 `EstimacionPasoCamion` (value object separado para estimaciones)

Representa explícitamente una hora o ventana aproximada de paso del camión recolector, separada de los datos municipales confirmados (`FR-003`, `FR-005.3`).

| Campo | Tipo Dart | Regla |
|-------|-----------|-------|
| `horaEstimadaInicio` | `HoraMinuto` | Reutiliza `HoraMinuto` (`002`), siempre tratada como estimación |
| `horaEstimadaFin` | `HoraMinuto?` | Opcional; si existe, debe cumplir `horaEstimadaFin >= horaEstimadaInicio` |
| `notaReferencial` | `String?` | Aclaración operativa publicada por el municipio (opcional) |

- **Nota de diseño**: La presencia o ausencia de `EstimacionPasoCamion` es opcional (aclaración Q3); si en Firestore viene mal formada (`horaFin < horaInicio` o formato inválido), el mapper la descarta (`null`) sin inventar valores ni degradar un estado confirmado válido.

### 1.3 `EstadoRecorridoOficial`

Representa el registro crudo leído desde `/estados_recorrido/{barrioId}`.

| Campo | Tipo Dart | Obligatorio (Q3) | Regla / Validación |
|-------|-----------|------------------|--------------------|
| `barrioId` | `String` | Sí | No vacío; coincide con el ID de `/barrios/{barrioId}` (`001`) |
| `estadoOperativo` | `EstadoOperativoRecorrido?` | Sí | Debe ser uno de los 5 valores oficiales conocidos |
| `estadoConfirmacion` | `EstadoConfirmacion` | Sí | Reutiliza enum de `001` (`confirmado` \| `noConfirmado`) |
| `fuente` | `String?` | Sí | No nulo ni vacío tras `trim()` |
| `actualizadoEl` | `DateTime?` | Sí | UTC; obligatorio y no mayor a `ahoraUtc + 15 min` |
| `validoHasta` | `DateTime?` | No | UTC opcional; si existe y es anterior a `actualizadoEl + 2 h`, adelanta el vencimiento |
| `activo` | `bool` | Sí | `false` equivale a ausencia de publicación vigente |
| `tramoActual` | `String?` | No | Breve descripción de tramo publicada oficialmente (si falta, `"No publicado"`) |
| `nombreFunda` | `String?` | No | Nombre oficial de funda publicado en el reporte |
| `claveColorFunda` | `String?` | No | Clave visual (`verde`, `azul`, `negra`, etc.) para `BadgeFunda` |
| `estimacionPaso` | `EstimacionPasoCamion?` | No | Siempre tratada como estimación referencial |

### 1.4 Reglas de `evaluarFiabilidadRecorrido(EstadoRecorridoOficial registro, DateTime ahoraUtc)`

Constantes en `lib/features/recorrido/domain/fiabilidad_recorrido.dart`:
- `umbralVigenciaRecorrido = Duration(hours: 2)` (aclaración Q2)
- `toleranciaFechaFuturaRecorrido = Duration(minutes: 15)`

Orden estricto de evaluación:
1. Si `registro.barrioId.trim().isEmpty` o `registro.estadoOperativo == null` o `registro.fuente == null` o `registro.fuente!.trim().isEmpty` o `registro.actualizadoEl == null` → `Fiabilidad.incompleto`.
2. Si `actualizadoEl.toUtc().isAfter(ahoraUtc.toUtc().add(toleranciaFechaFuturaRecorrido))` → `Fiabilidad.incompleto`.
3. Si `registro.estadoConfirmacion != EstadoConfirmacion.confirmado` → `Fiabilidad.noConfirmado`.
4. Calcular límite efectivo de vigencia:
   - `limitePorDefecto = actualizadoEl.toUtc().add(umbralVigenciaRecorrido)`
   - Si `validoHasta != null && validoHasta.toUtc().isBefore(limitePorDefecto)` → `limiteEfectivo = validoHasta.toUtc()`, sino `limiteEfectivo = limitePorDefecto`.
   - Si `ahoraUtc.toUtc().isAfter(limiteEfectivo)` → `Fiabilidad.vencido`.
5. En caso contrario → `Fiabilidad.vigente`.

### 1.5 `PublicacionRecorridoVerificada` y `EstadoConsultaRecorrido` (`sealed class`)

```text
PublicacionRecorridoVerificada
├── datos: EstadoRecorridoOficial
├── origen: OrigenDato        // OrigenDato.servidor | OrigenDato.cache (001)
└── fiabilidad: Fiabilidad    // vigente | vencido | noConfirmado | incompleto (001)

EstadoConsultaRecorrido (sealed)
├── RecorridoCargando()
├── RecorridoSinBarrioActivo(motivo: sinSeleccion | yaNoVigente | noVerificable, nombreRespaldo?)
├── RecorridoSinSeguimientoPublicado(
│     barrioId: String,
│     nombreBarrio: String,
│     origenPublicacion?: OrigenDato,
│     fiabilidadPublicacion?: Fiabilidad,
│     fuentePublicacion?: String,
│     actualizadoElPublicacion?: DateTime,
│     horarioApoyo?: HorarioConsultado,
│   )
├── RecorridoSinConexionSinDatos(barrioId: String, horarioApoyo?: HorarioConsultado)
├── RecorridoError(barrioId: String, tipo: TipoError, horarioApoyo?: HorarioConsultado)
└── RecorridoPublicadoDisponible(
      publicacion: PublicacionRecorridoVerificada,
      nombreBarrio: String,
      horarioApoyo?: HorarioConsultado,
    )
```

- **Regla de precedencia con `sinSeguimientoEnVivo`**:
  - Si no existe documento (`!exists`) o `!activo`: devuelve `RecorridoSinSeguimientoPublicado` sin metadatos de publicación (`origenPublicacion: null`, `fiabilidadPublicacion: null`).
  - Si existe documento con `estadoOperativo == sinSeguimientoEnVivo`: siempre devuelve `RecorridoSinSeguimientoPublicado` (nunca afirma seguimiento en vivo) y conserva `origenPublicacion`, `fiabilidadPublicacion` (evaluada con `evaluarFiabilidadRecorrido`), `fuentePublicacion` y `actualizadoElPublicacion` para mostrar trazabilidad y cualquier aviso de caché, vencimiento o confirmación pendiente si existen metadatos.
  - Si existe documento con `estadoOperativo == null` (desconocido o faltante): devuelve `RecorridoPublicadoDisponible` con `Fiabilidad.incompleto` advirtiendo `"Información incompleta o sin confirmar"` sin inventar etapa operativa.

---

## 2. Jerarquía 2: Simulación Paso a Paso Aislada (solo memoria / fuente demo)

Ubicación: `lib/features/recorrido/domain/simulacion_recorrido.dart` y `lib/features/recorrido/data/fuente_simulacion_demo.dart`

> **Regla de compilación**: Esta jerarquía NO referencia `EstadoRecorridoOficial`, `PublicacionRecorridoVerificada`, `OrigenDato`, `Fiabilidad`, `Barrio`, `HorarioBarrio` ni `ConfiguracionRecordatorios`. Sus identificadores y etiquetas están tipados exclusivamente como datos de ejemplo.

### 2.1 `EstadoReproduccionSimulacion` (enum)

| Valor | Significado en pantalla | Acciones válidas |
|-------|-------------------------|------------------|
| `listo` | `"Simulación lista para iniciar"` (Paso 1 de 5) | `Iniciar simulación`, `Siguiente paso` |
| `enCurso` | `"Simulación en curso"` (avance cada 3 s) | `Pausar`, `Reiniciar`, `Paso anterior`, `Siguiente paso` |
| `pausado` | `"Simulación pausada"` (detenida en paso actual) | `Reanudar`, `Reiniciar`, `Paso anterior`, `Siguiente paso` |
| `completado` | `"Simulación completada"` (Paso 5 de 5) | `Reiniciar`, `Paso anterior` |

### 2.2 `EtapaSimulacionRecorrido`

| Campo | Tipo Dart | Regla |
|-------|-----------|-------|
| `numeroPaso` | `int` | `1..5` |
| `totalPasos` | `int` | `5` |
| `tituloEtapa` | `String` | Título claro en español de Loja (ej. `"Preparación de funda (Ejemplo)"`) |
| `descripcionCiudadana` | `String` | Explicación cotidiana de la etapa sobre `"Sector de ejemplo — Loja"` |
| `horaIlustrativaEjemplo` | `String` | Texto explícito (ej. `"Ejemplo ilustrativo: 07:05"`) |
| `nombreFundaEjemplo` | `String` | Ej. `"Funda verde de ejemplo (orgánicos)"` |
| `claveColorFundaEjemplo` | `String` | `"verde"` |
| `mensajeVisualEjemplo` | `String` | Aviso visual en pantalla etiquetado como `"Simulación"`, nunca notificación del SO |

### 2.3 `EstadoSimulacionRecorrido`

| Campo | Tipo Dart | Invariante |
|-------|-----------|------------|
| `etiquetaPersistente` | `String` | Constante `"Simulación · Demo · Dato de ejemplo"` (no vacía, siempre renderizada) |
| `avisoAislamiento` | `String` | Constante explicando que no es GPS en vivo ni alerta real del teléfono |
| `sectorEjemplo` | `String` | Constante `"Sector de ejemplo — Loja (Dato ficticio)"` |
| `estadoReproduccion` | `EstadoReproduccionSimulacion` | Controlado por `SimulacionRecorridoController` |
| `indiceEtapaActual` | `int` | Rango estricto `0 <= indiceEtapaActual < etapas.length` (`0..4`) |
| `etapas` | `List<EtapaSimulacionRecorrido>` | Lista inmutable de 5 etapas provista por `FuenteSimulacionDemo` |

### 2.4 Transiciones de `SimulacionRecorridoController`

```text
[listo (paso 1)]
   │
   ├── iniciar() ──────────────────────────► [enCurso (paso 1, Timer 3s)]
   │                                              │
   │                                  tick 3s     ├──► pasos 2 → 3 → 4
   │                                              │
   │                                  tick en 4   └──► [completado (paso 5, Timer cancelado)]
   │
   ├── pausar() (desde enCurso) ───────────► [pausado (paso actual, Timer cancelado)]
   │
   ├── reanudar() (desde pausado) ─────────► [enCurso (desde paso actual, Timer 3s)]
   │
   ├── avanzarPaso() / retrocederPaso() ───► mueve índice ±1 dentro de 0..4;
   │                                         si estaba enCurso, cancela Timer y pasa a pausado
   │                                         (o completado si alcanza índice 4)
   │
   └── reiniciar() (desde cualquier estado)► cancela Timer, vuelve a [listo (paso 1)]
```
