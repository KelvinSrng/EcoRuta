# Contrato de interfaz: Horarios estimados y fundas por barrio

**Feature**: `002-horarios-y-funda-por-barrio` | **Idioma**: español (Loja, Ecuador) | **Fuente de textos**: `lib/core/textos/textos_es.dart`

Esta interfaz se integra directamente dentro de `BarrioActivoScreen` (`/`) cuando el estado de `001` es `BarrioActivo` (aclaración Q1).

## Orden de lectura en `BarrioActivoScreen`

1. Encabezado del barrio activo + procedencia del registro del barrio (`001`).
2. Sección **Próxima recolección** (`TarjetaProximaRecoleccion`).
3. Sección **Calendario semanal** (`ListaTurnosSemanales`).
4. Trazabilidad del calendario (`Fuente: ...`, `Actualizado el ...` e `IndicadorEstadoDato` del calendario) + botón `"Reintentar"` cuando corresponda.
5. Acción `"Cambiar barrio"` (`001`).

## Indicadores de tipo/color de funda (`BadgeFunda`)

Siempre combinan **icono + nombre oficial + color accesible (contraste ≥ 4.5:1)** y `Semantics` (FR-013, aclaración Q4).

| `claveColorFunda` | Icono (Material) | Color de apoyo | Texto mostrado |
|-------------------|------------------|----------------|----------------|
| `verde` | `eco` | Verde oscuro/suave | `nombreFunda` oficial |
| `azul` | `recycling` | Azul oscuro/suave | `nombreFunda` oficial |
| `negra` | `delete_outline` | Carbón/gris neutro | `nombreFunda` oficial |
| `blanca` / `gris` | `inventory_2_outlined` | Gris pizarra | `nombreFunda` oficial |
| Otra / nula | `shopping_bag_outlined` | Gris pizarra | `nombreFunda` oficial |
| `nombreFunda` ausente | `help_outline` | Ámbar | `"Funda pendiente de confirmación"` |

## Textos obligatorios de estimación y trazabilidad

| Elemento | Texto exacto / plantilla |
|----------|--------------------------|
| Título resumen | `"Próxima recolección"` |
| Etiqueta de día | `"Hoy"`, `"Mañana"` o `"Próximo {día}"` (ej. `"Próximo miércoles"`) |
| Etiqueta de ventana estimada | `"Horario estimado: {HH:mm} – {HH:mm}"` |
| Nota obligatoria de estimación (FR-005) | `"Horario estimado (referencial): la hora de paso puede variar por tráfico, clima u operación municipal."` |
| Turno de hoy concluido (aclaración Q2) | `"Ventana estimada concluida hoy"` |
| Turno sin ventana horaria (aclaración Q3) | `"Horario estimado no disponible"` *(aplica también si falta solo `horaInicio` o solo `horaFin`)* |
| Turno sin funda (aclaración Q3) | `"Funda pendiente de confirmación"` |
| Título lista semanal | `"Calendario semanal del barrio"` |

## Estados del módulo de horarios (`FR-012`)

| Estado | Mensaje | Acción | Semantics |
|--------|---------|--------|-----------|
| Cargando | `"Cargando horarios y fundas del barrio…"` | — | `liveRegion` |
| En caché (`origen == cache`) | Indicador `"Datos guardados sin conexión"` + calendario + fecha original | `"Reintentar"` | `liveRegion` en indicador |
| Vencido (>30 días) | Indicador `"Información vencida: puede haber cambiado"` + resumen y calendario visibles | `"Reintentar"` | `liveRegion` |
| No confirmado | Indicador `"Pendiente de confirmación municipal"` + resumen y calendario visibles | — | `liveRegion` |
| Incompleto | Indicador `"Información incompleta o sin confirmar"` + turnos válidos visibles marcando campos faltantes | — | `liveRegion` |
| Sin calendario publicado | `"Este barrio aún no tiene calendario de recolección publicado."` | `"Reintentar"` / `"Cambiar barrio"` | `liveRegion` |
| Sin conexión sin caché | `"No tienes conexión y aún no hay horarios guardados para este barrio."` | `"Reintentar"` | `liveRegion` |
| Error (tiempo agotado) | `"La consulta de horarios está tardando demasiado. Revisa tu conexión e intenta de nuevo."` | `"Reintentar"` | `liveRegion` |
| Error (servicio) | `"No pudimos consultar los horarios de este barrio en este momento."` | `"Reintentar"` | `liveRegion` |

## Reglas de accesibilidad y diseño

- Un solo desplazamiento vertical en `BarrioActivoScreen`, `SafeArea` respetada, áreas táctiles ≥ 48×48 dp.
- Sin desbordamientos ni texto recortado con `textScaler: 2.0`.
- Cada tarjeta de turno y el resumen de próxima recolección usan `Semantics(container: true)` anunciando: día, ventana estimada (o no disponible), nombre oficial de funda y estado de conclusión si aplica.
