# Contrato de Interfaz y Accesibilidad: Estado del recorrido y Simulación (Demo)

**Feature**: `005-estado-recorrido-y-simulacion` | **Principios**: I, II, III y VI

## 1. Puntos de entrada y rutas

| Origen | Elemento UI | Destino / Comportamiento |
|--------|-------------|--------------------------|
| `BarrioActivoScreen` (`"Tu barrio en Loja"`) | `TarjetaResumenEstadoRecorrido` (solo estado real) | Navega a `/estado-recorrido` (abre en modo `"Estado real"`) |
| `SeleccionBarrioScreen` (`"Elige tu barrio"`) | Botón en banner sin barrio (`"Estado del recorrido y Demo"`) | Navega a `/estado-recorrido` (muestra `"Sin barrio activo"` + acceso directo a `"Simulación (Demo)"`) |
| `EstadoRecorridoScreen` (`/estado-recorrido`) | Selector superior de dos modos | Alterna entre `"Estado real"` (por defecto) y `"Simulación (Demo)"` |

## 2. Matriz de los 10 estados reales obligatorios (`FR-006`, `SC-002`)

Todos los estados combinan **icono + texto en español de Loja + color de apoyo** (contraste ≥ 4.5:1) y al menos una acción útil (`minHeight: 48 dp`):

| # | Estado | Indicador / Color | Mensaje principal | Acciones disponibles |
|---|--------|-------------------|-------------------|----------------------|
| 1 | Cargando | `Icons.hourglass_top` · Gris caché | `"Consultando estado del recorrido…"` | — |
| 2 | Oficial en vivo confirmado vigente | `Icons.verified` + icono operativo · Verde confirmado | Estado operativo oficial, tramo (si consta), funda/turno, estimación referencial (si consta), fuente y fecha/hora ECT | `"Reintentar"` |
| 3 | Caché offline (+ vencido si aplica) | `Icons.cloud_off` · Gris caché (+ `Icons.history` Ámbar si vencido) | `"Datos guardados sin conexión"` manteniendo fuente y fecha/hora original | `"Reintentar"` |
| 4 | Sin conexión y sin caché | `Icons.wifi_off` · Gris caché | `"No tienes conexión y aún no hay un estado del recorrido guardado para tu barrio."` | `"Reintentar"`, `"Abrir Simulación (Demo)"` |
| 5 | Dato vencido (`> 2 h` o `validoHasta` superado) | `Icons.history` · Ámbar aviso | `"Información vencida: puede haber cambiado"` + último estado, fuente y fecha/hora original | `"Reintentar"` |
| 6 | Información incompleta | `Icons.report_problem` · Ámbar oscuro | `"Información incompleta o sin confirmar"` (sin inventar campos faltantes) | `"Reintentar"` |
| 7 | Pendiente de confirmación municipal | `Icons.help_outline` · Ámbar aviso | `"Pendiente de confirmación municipal"` (no presentado como seguimiento en vivo) | `"Reintentar"` |
| 8 | Sin barrio activo / no vigente / no verificable | `Icons.location_city_outlined` · Ámbar aviso | `"Sin barrio activo"` o `"Barrio ya no vigente"` / `"No verificable"` | `"Elegir barrio"` / `"Elegir otro barrio"`, `"Abrir Simulación (Demo)"` |
| 9 | Ausencia real de seguimiento en vivo publicado | `Icons.route_outlined` · Gris caché / Ámbar informativo | `"Sin seguimiento en tiempo real publicado"` + referencia estimada de `002` si existe | `"Reintentar"`, `"Abrir Simulación (Demo)"` |
| 10 | Error o timeout (≤ 10 s) | `Icons.error_outline` / `Icons.schedule` · Rojo error | Mensaje comprensible de fallo o demora excesiva | `"Reintentar"`, `"Abrir Simulación (Demo)"` |

## 3. Reglas de accesibilidad y diseño móvil (`FR-013`, `FR-014`, `SC-005`)

- **SafeArea y columna única**: Toda la vista usa `SafeArea` y desplazamiento vertical en una sola columna (`padding: 16`).
- **Tamaños táctiles**: Todos los botones de selector, controles de reproducción (`Iniciar`, `Pausar`, `Reanudar`, `Reiniciar`, `Paso anterior`, `Siguiente paso`), `Reintentar` y `Elegir barrio` tienen área mínima `>= 48×48 dp`.
- **Escala 200 % en `320×640`**: Uso de `Wrap`, `Flexible`/`Expanded` y texto multilínea sin `maxLines: 1` restrictivo en etiquetas críticas para garantizar cero `RenderFlex overflow` y cero recortes horizontales.
- **Lector de pantalla (`Semantics` y `liveRegion`)**:
  - Indicadores de estado real (`IndicadorEstadoDato` con `anunciarCambios: true`) anuncian cambios de procedencia/fiabilidad.
  - En `"Simulación (Demo)"`, un único nodo de cabecera (`Semantics(container: true, liveRegion: true)`) resume el estado y paso actual (`"Simulación en curso. Paso X de 5: <título>"`) sin saturar el lector ni interrumpir el foco de los botones.
  - Los distintivos de funda reutilizan `BadgeFunda` (icono + nombre oficial + color de contraste).
