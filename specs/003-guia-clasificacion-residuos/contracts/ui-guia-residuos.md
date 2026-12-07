# Contrato de interfaz: Guía de clasificación de residuos por tipo de funda

**Feature**: `003-guia-clasificacion-residuos` | **Idioma**: español (Loja, Ecuador) | **Fuente de textos**: `lib/core/textos/textos_es.dart`

## 1. Puntos de entrada (`Q1`) y ruta

- **Ruta dedicada**: `/guia-residuos` (`GuiaResiduosScreen`), aceptando `FiltroGuiaInicial?` opcional.
- **Accesos generales (sin exigir barrio, cuenta ni GPS)**:
  1. En `SeleccionBarrioScreen` (`"Elige tu barrio"`): botón habilitado `"Guía oficial de residuos"` junto al banner de funciones dependientes del barrio (manteniendo `"Horarios, funda y recordatorios"` deshabilitado hasta elegir barrio).
  2. En `BarrioActivoScreen` (`"Tu barrio en Loja"`): botón `"Guía oficial de residuos y fundas"` bajo la acción de cambio/gestión del barrio.
- **Acceso contextual desde `002`**:
  - Al tocar/activar un `BadgeFunda` con `nombreFunda` oficial en `TarjetaProximaRecoleccion` o `ListaTurnosSemanales`, navega a `/guia-residuos` con `FiltroGuiaInicial(claveColorFunda, nombreFunda)`.

## 2. Estructura y orden de lectura en `GuiaResiduosScreen` (`Q3`, `Q4`)

1. Barra superior (`AppBar`): título `"Guía de residuos"`.
2. Aviso contextual (solo si llegó con `FiltroGuiaInicial` y no hubo categoría confirmada):
   - Categoría existe pero es `no_confirmado`: `"Esta categoría aún está pendiente de confirmación municipal."`
   - Funda nueva / sin categoría coincidente: `"Aún no hay guía detallada confirmada para «{nombreFunda}»."`
3. Banner de estado de catálogo general (`IndicadorEstadoDato`: `"Datos guardados sin conexión"`, `"Información vencida: puede haber cambiado"`, `"Información incompleta o sin confirmar"`, `"Información municipal confirmada"`) + `"Reintentar"` si aplica.
4. Campo buscador fijo arriba: etiqueta `"Buscar residuo"`, pista `"Ej. cáscaras, botella plástica, pilas"` + botón `"Limpiar búsqueda"` (`≥ 48×48 dp`).
5. Cuerpo dinámico según el buscador:
   - **Si hay texto en el buscador**:
     - Lista de tarjetas `TarjetaResiduoClasificado` para coincidencias en `BuscadorResiduos`.
     - Si 0 coincidencias: estado explícito `"No encontramos una clasificación confirmada para «{consulta}»."` + `"Para evitar errores o mezclas, no asignamos fundas sin confirmación oficial."` + botones `"Limpiar búsqueda"` y explorar categorías.
   - **Si el buscador está vacío**:
     - Tarjetas expandibles `TarjetaGuiaFunda` por cada categoría de funda (desplegada por defecto la que coincida con `FiltroGuiaInicial` si está confirmada), más la tarjeta propia de `"Manejo especial (no en fundas domiciliarias)"` al final si existen ítems o categoría oficial publicada (`Q4`).

## 3. Reglas estrictas de representación (`Q2`, `Q4`, `Q5`, `FR-012`)

| Tipo de ficha / estado | Qué se muestra | Qué se oculta / prohíbe | Indicador multimodal |
|------------------------|----------------|-------------------------|----------------------|
| Categoría `confirmado` (`vigente`, `vencido` > 90 días, o `incompleto`) | Nombre oficial, listas `"Sí va"` / `"No va"` (si existen), indicaciones, `Fuente: ...`, `Actualizado el ...` | Nunca inventar listas faltantes (`incompleto` advierte sin rellenar) | Icono + nombre funda + color accesible (`BadgeFunda`) + `IndicadorEstadoDato` |
| Categoría `noConfirmado` (`Q2`) | Nombre de categoría + aviso `"Pendiente de confirmación municipal"` + fuente/fecha si constan | **Oculta** listas `"Sí va"`, `"No va"`, resumen e indicaciones categóricas | Icono `help_outline` + texto + color ámbar |
| Residuo `enFunda` confirmado | Nombre, `BadgeFunda`, `nota` si existe, fuente y fecha | — | `BadgeFunda` + `IndicadorEstadoDato` |
| Residuo `manejoEspecial` confirmado | Nombre, etiqueta `"Manejo especial (no en fundas domiciliarias)"`, `nota`, fuente y fecha | **Nunca** asignarlo a una funda domiciliaria común | Icono `warning_amber_rounded` + texto + color ámbar oscuro |
| Residuo `noConfirmado` o `sinClasificacionConfirmada` (`Q2`) | Nombre del residuo + aviso `"Pendiente de confirmación municipal"` / `"Sin clasificación municipal confirmada"` + fuente/fecha si constan | **Oculta** cualquier funda asignada y cualquier `nota` instructiva | Icono `help_outline` + texto + color ámbar |

## 4. Estados de carga, error y sin conexión (`FR-011`)

| Estado | Mensaje | Acción | Semantics |
|--------|---------|--------|-----------|
| Cargando | `"Cargando guía oficial de residuos…"` | — | `liveRegion` |
| En caché (`origen == cache`) | `"Datos guardados sin conexión"` + contenido guardado y fechas originales | `"Reintentar"` | `liveRegion` en indicador |
| Sin conexión sin caché | `"No tienes conexión y aún no hay guía de residuos guardada en tu teléfono."` | `"Reintentar"` | `liveRegion` |
| Error (tiempo agotado 10 s) | `"La consulta de la guía está tardando demasiado. Revisa tu conexión e intenta de nuevo."` | `"Reintentar"` | `liveRegion` |
| Error (servicio) | `"No pudimos consultar la guía de residuos en este momento."` | `"Reintentar"` | `liveRegion` |
| Catálogo vacío | `"Todavía no hay reglas de clasificación registradas en la guía municipal."` | `"Reintentar"` | `liveRegion` |

## 5. Reglas de accesibilidad y diseño móvil

- Diseño vertical de una sola columna dentro de `SafeArea`, sin desbordes con `textScaler: 2.0` en viewport `320×640`.
- Áreas táctiles ≥ `48×48 dp` en tarjetas expandibles, buscador, limpiar búsqueda, acceso desde funda en `002` y botones de acción.
- Cada `TarjetaGuiaFunda` y `TarjetaResiduoClasificado` expone `Semantics` claro anunciando estado expandido/contraído, funda, manejo especial o falta de confirmación sin depender del color.
