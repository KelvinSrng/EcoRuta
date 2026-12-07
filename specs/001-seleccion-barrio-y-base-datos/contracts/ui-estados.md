# Contrato de interfaz: Pantallas, estados y textos

**Feature**: `001-seleccion-barrio-y-base-datos` | **Idioma**: español (Loja, Ecuador) | **Fuente de textos**: `lib/core/textos/textos_es.dart`

Este contrato define lo que la persona usuaria ve y oye en cada estado. Las pruebas de widgets deben verificar textos, iconos, `Semantics` y acciones.

## Pantallas

| Pantalla | Ruta | Cuándo aparece |
|----------|------|----------------|
| Selección de barrio | `/seleccion-barrio` | Primer uso, preferencia ilegible, "Cambiar barrio" o "Elegir otro barrio" |
| Barrio activo | `/` | Hay una preferencia válida |

## Indicadores de procedencia y fiabilidad (`IndicadorEstadoDato`)

Siempre llevan **icono + texto + color** y `Semantics` con el mismo texto (FR-013).

| Situación | Icono (Material) | Texto | Color de apoyo |
|-----------|------------------|-------|----------------|
| `vigente` | `verified` | "Información municipal confirmada" | Verde |
| Origen `cache` | `cloud_off` | "Datos guardados sin conexión" | Gris azulado |
| `vencido` | `history` | "Información vencida: puede haber cambiado" | Ámbar |
| `noConfirmado` | `help_outline` | "Pendiente de confirmación municipal" | Ámbar |
| `incompleto` | `report_problem` | "Información incompleta o sin confirmar" | Ámbar oscuro |

El indicador de fiabilidad siempre se muestra según el estado del registro (`vigente`, `vencido`, `noConfirmado` o `incompleto`). Cuando el origen es `cache`, se muestra **adicionalmente** el indicador `"Datos guardados sin conexión"` junto al de fiabilidad (por ejemplo, `"Datos guardados sin conexión"` + `"Información municipal confirmada"` si la copia en caché tiene ≤ 90 días y está completa, o + `"Información vencida: puede haber cambiado"` si supera los 90 días). Ambos se anuncian al lector de pantalla.

## Metadatos obligatorios en la ficha del barrio

- "Fuente: {fuente}" (se omite la línea si falta y se muestra el indicador `incompleto`)
- "Actualizado el {d de MMMM de y}" (se omite si falta; nunca se usa la fecha del teléfono)
- "Parroquia: {parroquia}" (solo si existe)

## Estados de pantalla y textos

| Estado | Mensaje principal | Acción | Semantics |
|--------|-------------------|--------|-----------|
| Cargando | "Cargando barrios…" | — | `liveRegion` |
| Sin conexión con caché | Indicador "Datos guardados sin conexión" + lista o ficha | "Reintentar" | `liveRegion` en el indicador |
| Sin conexión sin datos | "No tienes conexión y aún no hay barrios guardados en tu teléfono." | "Reintentar" | `liveRegion` |
| Error (tiempo agotado) | "La consulta está tardando demasiado. Revisa tu conexión e intenta de nuevo." | "Reintentar" | `liveRegion` |
| Error (servicio) | "No pudimos consultar el catálogo de barrios en este momento." | "Reintentar" | `liveRegion` |
| Catálogo vacío | "Todavía no hay barrios registrados con cobertura municipal." | "Reintentar" | `liveRegion` |
| Búsqueda sin resultados | "No encontramos \"{búsqueda}\" en los barrios con cobertura registrada." | "Limpiar búsqueda" | `liveRegion` |
| Barrio ya no vigente | Título: "Barrio ya no vigente". Subtítulo: "{nombreRespaldo} ya no figura en el catálogo vigente del Municipio." | "Elegir otro barrio" | `liveRegion` |
| Barrio no verificable | "No pudimos verificar la información de {nombreRespaldo}." | "Reintentar" / "Cambiar barrio" | `liveRegion` |
| Funciones dependientes sin barrio (banner en `/seleccion-barrio` y guardia de ruta en `/`) | "Elige tu barrio para ver esta información." | "Elegir barrio" (botón deshabilitado o redirección a selección según contexto) | `hint` explicando que requiere barrio |

## Elementos interactivos

| Elemento | Requisito |
|----------|-----------|
| Campo de búsqueda | Etiqueta "Buscar barrio", sugerencia "Nombre, parroquia o sector"; botón para limpiar con etiqueta "Limpiar búsqueda" |
| Elemento de lista | Área ≥ 48×48 dp; si `parroquia` existe, anuncia `"{nombreOficial}, parroquia {parroquia}, {estado}. Botón, toca dos veces para elegir"`; si `parroquia` es nula o vacía, omite la cláusula de parroquia (`"{nombreOficial}, {estado}. Botón, toca dos veces para elegir"`) |
| "Cambiar barrio" | Visible siempre en la pantalla de barrio activo (FR-005), ≥ 48×48 dp |
| Toques repetidos | Se ignoran mientras se guarda la selección (sin estados inconsistentes) |

## Diseño y accesibilidad

- `SafeArea` en todas las pantallas. Diseño de una columna con desplazamiento vertical.
- Sin texto recortado ni superpuesto con `textScaler` 2.0 (se verifica con prueba de widget).
- Contraste mínimo 4.5:1 para texto normal.
- El orden de foco del lector de pantalla es: título → indicador de estado → contenido → acciones.
