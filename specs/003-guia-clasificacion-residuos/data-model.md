# Data Model: Guía oficial de clasificación de residuos por tipo de funda

**Feature**: `003-guia-clasificacion-residuos` | **Date**: 2026-12-03 | **Plan**: [plan.md](./plan.md) | **Research**: [research.md](./research.md)

Reutiliza `EstadoConfirmacion`, `OrigenDato` (`servidor`, `cache`), `Fiabilidad` (`incompleto`, `noConfirmado`, `vencido`, `vigente`) y `TipoError` definidos en `001-seleccion-barrio-y-base-datos`.

## Visión general

```mermaid
classDiagram
    class GuiaFunda {
      +String id
      +String nombreFunda
      +String? claveColorFunda
      +bool esManejoEspecial
      +int orden
      +String? resumen
      +List~String~ residuosIncluidos
      +List~String~ residuosExcluidos
      +String? indicaciones
      +EstadoConfirmacion estadoConfirmacion
      +String? fuente
      +DateTime? actualizadoEl
      +bool activo
    }
    class ResiduoClasificado {
      +String id
      +String nombre
      +List~String~ palabrasClave
      +DisposicionResiduo disposicion
      +String? guiaFundaId
      +String? nombreFunda
      +String? claveColorFunda
      +String? nota
      +EstadoConfirmacion estadoConfirmacion
      +String? fuente
      +DateTime? actualizadoEl
      +bool activo
    }
    class GuiaConsultada {
      +List~CategoriaGuiaConsultada~ categorias
      +List~ResiduoConsultado~ residuos
      +CategoriaEspecialConsultada? seccionEspecial
      +OrigenDato origen
      +Fiabilidad fiabilidadGeneral
    }
    class EstadoGuiaResiduos {
      <<sealed>>
    }
    GuiaConsultada --> GuiaFunda : agrupa 0..n
    GuiaConsultada --> ResiduoClasificado : agrupa 0..n
    EstadoGuiaResiduos --> GuiaConsultada
```

---

## 1. `GuiaFunda` y `CategoriaGuiaConsultada`

### `GuiaFunda` (entidad de dominio)

| Campo | Tipo Dart | Obligatorio | Origen Firestore (`/guia_fundas/{fundaId}`) | Reglas de validación |
|-------|-----------|-------------|----------------------------------------------|----------------------|
| `id` | `String` | Sí | ID del documento | Identificador único (ej. `"verde"`, `"azul"`, `"negra"`, `"manejo-especial"`) |
| `nombreFunda` | `String` | Sí | `nombreFunda` | Cadena recortada no vacía; si falta, el documento se descarta en el mapper |
| `claveColorFunda` | `String?` | No | `claveColorFunda` | `"verde"`, `"azul"`, `"negra"`, `"blanca"`, `"gris"`, `"especial"`, `"otra"` o nulo |
| `esManejoEspecial` | `bool` | Sí (default `false`) | `esManejoEspecial` | `true` si representa la categoría de manejo especial |
| `orden` | `int` | Sí (default `999`) | `orden` | Orden explícito de presentación en lista |
| `resumen` | `String?` | No | `resumen` | Descripción breve opcional |
| `residuosIncluidos` | `List<String>` | Sí (puede ser `[]`) | `residuosIncluidos` | Cadenas no vacías para `"Sí va"` |
| `residuosExcluidos` | `List<String>` | Sí (puede ser `[]`) | `residuosExcluidos` | Cadenas no vacías para `"No va"` |
| `indicaciones` | `String?` | No | `indicaciones` | Recomendación operativa oficial opcional |
| `estadoConfirmacion` | `EstadoConfirmacion` | Sí | `estadoConfirmacion` | `"confirmado"` → `confirmado`; cualquier otro/ausente → `noConfirmado` |
| `fuente` | `String?` | Sí para `vigente` | `fuente` | Si falta o está vacía, `incompleto` |
| `actualizadoEl` | `DateTime?` | Sí para `vigente` | `actualizadoEl` (`Timestamp`) | Si falta o está >1 día en el futuro, `incompleto` |
| `activo` | `bool` | Sí | `activo` | Solo registros con `activo == true` entran al catálogo |

### `CategoriaGuiaConsultada`

- Combina `GuiaFunda categoria`, `OrigenDato origen` y `Fiabilidad fiabilidad`.
- Propiedad derivada `bool get puedeMostrarInstrucciones`: `fiabilidad != Fiabilidad.noConfirmado` (por aclaración Q2, cuando `fiabilidad == noConfirmado`, la vista oculta `resumen`, `residuosIncluidos`, `residuosExcluidos` e `indicaciones`).

---

## 2. `DisposicionResiduo`, `ResiduoClasificado` y `ResiduoConsultado`

### `DisposicionResiduo` (enum)

| Valor | Origen Firestore (`disposicion`) | Significado |
|-------|----------------------------------|-------------|
| `enFunda` | `"en_funda"` | Residuo domiciliario asignado a un tipo de funda |
| `manejoEspecial` | `"manejo_especial"` | Residuo especial que no debe ir en fundas domiciliarias |
| `sinClasificacionConfirmada` | `"sin_confirmacion"` o valor desconocido | Sin instrucción categórica confirmada |

### `ResiduoClasificado` (entidad de dominio)

| Campo | Tipo Dart | Obligatorio | Origen Firestore (`/residuos_clasificados/{id}`) | Reglas de validación |
|-------|-----------|-------------|-------------------------------------------------|----------------------|
| `id` | `String` | Sí | ID del documento | Identificador único |
| `nombre` | `String` | Sí | `nombre` | Cadena no vacía; si falta, el documento se descarta |
| `palabrasClave` | `List<String>` | Sí | `palabrasClave` | Términos cotidianos registrados en fuente oficial (strings no vacíos) |
| `disposicion` | `DisposicionResiduo` | Sí | `disposicion` | Mapeo estricto; desconocidos → `sinClasificacionConfirmada` |
| `guiaFundaId` | `String?` | No | `guiaFundaId` | Enlace opcional a `/guia_fundas/{fundaId}` |
| `nombreFunda` | `String?` | No | `nombreFunda` | Si `disposicion == enFunda` y falta `nombreFunda` (sin categoría confirmada), `incompleto` |
| `claveColorFunda` | `String?` | No | `claveColorFunda` | `"verde"`, `"azul"`, `"negra"`, `"blanca"`, `"gris"`, o heredada de `GuiaFunda` confirmada |
| `nota` | `String?` | No | `nota` | Indicación oficial (ej. limpiar y secar) |
| `estadoConfirmacion` | `EstadoConfirmacion` | Sí | `estadoConfirmacion` | `"confirmado"` → `confirmado`; otro/ausente → `noConfirmado` |
| `fuente` | `String?` | Sí para `vigente` | `fuente` | Si falta o está vacía, `incompleto` |
| `actualizadoEl` | `DateTime?` | Sí para `vigente` | `actualizadoEl` (`Timestamp`) | Si falta o está >1 día en el futuro, `incompleto` |
| `activo` | `bool` | Sí | `activo` | Solo registros con `activo == true` entran al buscador |

### `ResiduoConsultado`

- Combina `ResiduoClasificado residuo`, `OrigenDato origen` y `Fiabilidad fiabilidad`.
- Propiedad derivada `bool get puedeMostrarInstruccion`: `fiabilidad != Fiabilidad.noConfirmado && residuo.disposicion != DisposicionResiduo.sinClasificacionConfirmada` (por aclaración Q2 y `FR-006`).

---

## 3. Reglas de fiabilidad (`evaluarFiabilidadGuia.dart`, umbral 90 días)

### `evaluarFiabilidadCategoria(GuiaFunda categoria, DateTime ahoraUtc)`

| Prioridad | Valor `Fiabilidad` | Condición | Efecto en UI |
|-----------|--------------------|-----------|--------------|
| 1 | `noConfirmado` | `categoria.estadoConfirmacion != EstadoConfirmacion.confirmado` | Muestra nombre + `"Pendiente de confirmación municipal"` + fuente/fecha si constan; **oculta** `"Sí va"`, `"No va"` e `indicaciones` |
| 2 | `incompleto` | Falta `fuente` o `actualizadoEl`, `actualizadoEl > ahora + 1 día`, o (`!esManejoEspecial` y (`residuosIncluidos.isEmpty \|\| residuosExcluidos.isEmpty`)) o (`esManejoEspecial` y `residuosIncluidos.isEmpty`) | Muestra listas válidas disponibles + `"Información incompleta o sin confirmar"` |
| 3 | `vencido` | `ahoraUtc.difference(actualizadoEl) > Duration(days: 90)` | Muestra categoría completa + `"Información vencida: puede haber cambiado"` |
| 4 | `vigente` | Ninguna de las anteriores | Muestra categoría completa + `"Información municipal confirmada"` |

### `evaluarFiabilidadResiduo(ResiduoClasificado residuo, DateTime ahoraUtc, {GuiaFunda? categoriaVinculada})`

| Prioridad | Valor `Fiabilidad` | Condición | Efecto en UI |
|-----------|--------------------|-----------|--------------|
| 1 | `noConfirmado` | `estadoConfirmacion != EstadoConfirmacion.confirmado`, `disposicion == sinClasificacionConfirmada`, o `categoriaVinculada?.estadoConfirmacion == EstadoConfirmacion.noConfirmado` | Muestra nombre + `"Pendiente de confirmación municipal"` + fuente/fecha si constan; **oculta** funda asignada y `nota` |
| 2 | `incompleto` | Falta `fuente` o `actualizadoEl`, `actualizadoEl > ahora + 1 día`, o (`disposicion == enFunda` y `nombreFunda` efectivo vacío) | Muestra ficha marcando `"Funda pendiente de confirmación"` si falta funda + `"Información incompleta o sin confirmar"` |
| 3 | `vencido` | `ahoraUtc.difference(actualizadoEl) > Duration(days: 90)` | Muestra resultado completo + `"Información vencida: puede haber cambiado"` |
| 4 | `vigente` | Ninguna de las anteriores | Muestra resultado completo + `"Información municipal confirmada"` |

---

## 4. `FiltroGuiaInicial` y `EstadoGuiaResiduos` (clase sellada)

### `FiltroGuiaInicial` (parámetro opcional de navegación contextual desde `002`)

- `String? claveColorFunda`
- `String? nombreFunda`

### `EstadoGuiaResiduos` (clase sellada)

| Estado | Datos | Cuándo ocurre | Acción principal |
|--------|-------|---------------|------------------|
| `GuiaCargando` | — | Consulta en curso (máximo 10 s) | — (`liveRegion`) |
| `GuiaDisponible` | `GuiaConsultada guia` | Existen categorías activas o residuos activos desde servidor o caché | Reintentar (si `origen == cache` o `fiabilidad` degradada) / buscar |
| `GuiaCatalogoVacio` | `OrigenDato origen` | Servidor o caché sin categorías ni residuos activos | Reintentar |
| `GuiaSinConexionSinDatos` | — | Error `unavailable` y caché vacía | Reintentar |
| `GuiaError` | `TipoError tipo` | `tiempoAgotado` (10 s) u otro error de servicio y caché vacía | Reintentar |

### Flujo de estados

```mermaid
stateDiagram-v2
    [*] --> GuiaCargando : abrir /guia-residuos
    GuiaCargando --> GuiaDisponible : catálogos con datos (servidor o caché)
    GuiaCargando --> GuiaCatalogoVacio : 0 categorías y 0 residuos válidos
    GuiaCargando --> GuiaSinConexionSinDatos : unavailable y caché vacía
    GuiaCargando --> GuiaError : timeout 10 s o error y caché vacía
    GuiaDisponible --> GuiaCargando : Reintentar
    GuiaCatalogoVacio --> GuiaCargando : Reintentar
    GuiaSinConexionSinDatos --> GuiaCargando : Reintentar
    GuiaError --> GuiaCargando : Reintentar
```
