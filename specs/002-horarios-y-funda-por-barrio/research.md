# Research: Consulta de horarios y tipo de funda por barrio

**Feature**: `002-horarios-y-funda-por-barrio` | **Date**: 2026-11-26 | **Plan**: [plan.md](./plan.md)

Este documento resuelve las decisiones técnicas para implementar `002-horarios-y-funda-por-barrio` sobre la base de `001-seleccion-barrio-y-base-datos` y la Constitución v2.1.0.

---

## R1. Colección `horarios_barrio` en Cloud Firestore

- **Decision**: Crear una colección raíz `/horarios_barrio/{barrioId}` (relación 1:1 con `/barrios/{barrioId}`). Cada documento contiene `barrioId`, `turnos[]` (`diaSemana` 1–7, `horaInicio`, `horaFin`, `nombreFunda`, `claveColorFunda`, `nota`), `estadoConfirmacion`, `fuente`, `actualizadoEl` y `activo`.
- **Rationale**: Permite leer en una sola operación `.doc(barrioId).get()` todo el calendario del barrio seleccionado sin descargar datos de otros barrios, facilita separar la vigencia del catálogo de barrios (90 días en `001`) de la vigencia de horarios (30 días en `002`), y garantiza por diseño que nunca se mezclen ni extrapolen horarios entre barrios (FR-010).
- **Alternatives considered**:
  - *Embeber horarios en `/barrios/{barrioId}`*: acopla dos ciclos de actualización y dos umbrales de vigencia distintos en el mismo documento.
  - *Subcolección `/barrios/{barrioId}/turnos/{id}`*: multiplica lecturas y complica evaluar la atomicidad de `fuente`, `actualizadoEl` y caché offline de un calendario completo.

## R2. Consulta, timeout (10 s), caché offline y cambio de barrio

- **Decision**:
  1. Consultar `firestore.collection('horarios_barrio').doc(barrioId).get(GetOptions(source: Source.server)).timeout(Duration(seconds: 10))`.
  2. Si el servidor responde con `exists == false` o `activo != true`, devolver **`HorarioSinPublicar`** sin recurrir a la caché (evita mostrar un calendario retirado).
  3. Ante `TimeoutException`, `FirebaseException` (`unavailable` u otro) o error inesperado, consultar `GetOptions(source: Source.cache)`. Si existe documento activo en caché, devolver **`HorarioDisponible(..., origen: OrigenDato.cache)`**. Si no existe o falla, devolver `HorarioSinConexionSinDatos` (`unavailable`) o `HorarioError` (`tiempoAgotado` / `servicio`).
  4. `HorarioBarrioController` observa (`ref.watch`) `barrioActivoControllerProvider`: cuando cambia el `barrioId` activo o pasa a `SinSeleccion`/`YaNoVigente`, descarta de inmediato el calendario previo y consulta solo el nuevo `barrioId` (FR-004).
- **Rationale**: Mantiene exactamente la semántica de `001`, usa `metadata.isFromCache` del SDK para el origen real y asegura cero arrastre de datos al cambiar de barrio.
- **Alternatives considered**: Guardar un caché en memoria indexado por varios `barrioId`; se descarta para evitar mostrar accidentalmente datos viejos de un barrio previo.

## R3. Zona horaria de Loja (Ecuador) y cálculo de `ProximaRecoleccion`

- **Decision**: Función pura `calcularProximaRecoleccion(List<TurnoRecoleccion> turnos, DateTime ahoraUtc)` que convierte `ahoraUtc` a la hora oficial de Loja (**ECT, UTC-5 fijo**, sin horario de verano) mediante `ahoraUtc.toUtc().subtract(const Duration(hours: 5))`. Evalúa primero los turnos de hoy (`deltaDias = 0`): si tienen `horaFin` y `minutosActuales > horaFin`, el turno se marca con `concluidoHoy = true` (`"Ventana estimada concluida hoy"`) y `"Próxima recolección"` avanza al siguiente turno futuro (`deltaDias` 1..7); si hoy no tiene hora estimada publicada, se mantiene `"Hoy"` todo el día.
- **Rationale**: Cumple el caso borde de zona horaria de Loja sin depender de la configuración horaria del teléfono ni añadir paquetes externos de zonas horarias (YAGNI), y aplica literalmente la aclaración Q2.
- **Alternatives considered**: Usar `DateTime.now()` en zona local del dispositivo (falla si el usuario viaja o cambia zona horaria) o añadir el paquete `timezone` (innecesario para UTC-5 fijo).

## R4. Reglas puras de fiabilidad (`evaluarFiabilidadHorario`) y datos parciales

- **Decision**: Reutilizar `enum Fiabilidad` (`incompleto`, `noConfirmado`, `vencido`, `vigente`) y `OrigenDato` (`servidor`, `cache`) de `001`. La función pura `evaluarFiabilidadHorario(HorarioBarrio horario, DateTime ahoraUtc)` evalúa en orden:
  1. `incompleto`: falta `fuente` o `actualizadoEl`, `actualizadoEl` está >1 día en el futuro, no hay turnos con `diaSemana` válido (1..7), o algún turno carece de `nombreFunda` o de ventana horaria completa (`horaInicio` y `horaFin`).
  2. `noConfirmado`: `estadoConfirmacion != EstadoConfirmacion.confirmado`.
  3. `vencido`: `ahoraUtc - actualizadoEl > 30 días` (aclaración Q5).
  4. `vigente`: en cualquier otro caso.
  Los turnos válidos con campo parcial siguen mostrándose en la UI con `"Horario estimado no disponible"` o `"Funda pendiente de confirmación"` (aclaración Q3).
- **Rationale**: Reutiliza los tipos y widgets de trazabilidad de `001` (`IndicadorEstadoDato`) sin duplicar lógica visual ni semántica.
- **Alternatives considered**: Crear un segundo enum de fiabilidad exclusivo para `002`; descartado por duplicación innecesaria.

## R5. Colores, iconos y accesibilidad de fundas (`ResolverVisualFunda`)

- **Decision**: Mapeo puro `resolverVisualFunda(String? claveColor)` para claves conocidas (`verde`, `azul`, `negra`, `blanca`, `gris`, con respaldo neutro `otra`/nula) que devuelve icono Material + paleta de contraste ≥ 4.5:1. El texto visible siempre muestra el `nombreFunda` oficial del documento (nunca sobrescribe ni traduce nombres oficiales ni rechaza colores nuevos, aclaración Q4).
- **Rationale**: Garantiza `FR-013` (color + icono + texto) e impide inventar reglas municipales.
- **Alternatives considered**: Enum cerrado de 2 colores; descartado en aclaración Q4.

## R6. Integración en pantalla principal (`BarrioActivoScreen`)

- **Decision**: Integrar `SeccionHorariosBarrio` directamente dentro de `BarrioActivoScreen` (`lib/features/barrios/presentation/barrio_activo_screen.dart`) debajo de la tarjeta del barrio cuando `EstadoBarrioActivo` es `BarrioActivo` (aclaración Q1), observando `horarioBarrioControllerProvider`. Las vistas de `SinSeleccion`, `YaNoVigente` y `NoVerificable` de `001` no muestran horarios.
- **Rationale**: Cero toques adicionales para ver funda y horario (< 15 s de `SC-001`) y total compatibilidad con el flujo de `001`.
- **Alternatives considered**: Ruta separada `/horarios` o barra inferior; descartado en aclaración Q1.

## R7. Reglas de seguridad (`firestore.rules`) y semilla del emulador

- **Decision**: Añadir en `firestore.rules` la regla `match /horarios_barrio/{barrioId} { allow get: if true; allow list, write: if false; }` (solo lectura puntual por `barrioId`, sin listado masivo ni escrituras desde cliente), ampliar `firebase/test/firestore.rules.test.js` y extender `firebase/seed/` con `horarios.seed.json` cargado por `cargar_semilla.js` solo cuando `FIRESTORE_EMULATOR_HOST` esté activo.
- **Rationale**: Mínimo privilegio estricto y cumplimiento de la Compuerta 4 de la Constitución v2.1.0.
- **Alternatives considered**: Permitir `list` público sobre `horarios_barrio`; innecesario porque la app consulta únicamente el documento del barrio activo.
