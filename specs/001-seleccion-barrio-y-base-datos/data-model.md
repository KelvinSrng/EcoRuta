# Data Model: Selección manual de barrio y base de consulta ciudadana

**Feature**: `001-seleccion-barrio-y-base-datos` | **Date**: 2026-11-26 | **Plan**: [plan.md](./plan.md) | **Research**: [research.md](./research.md)

## Visión general

```mermaid
classDiagram
    class Barrio {
      +String id
      +String nombreOficial
      +String? parroquia
      +List~String~ nombresAlternativos
      +EstadoConfirmacion estadoConfirmacion
      +String? fuente
      +DateTime? actualizadoEl
      +bool activo
    }
    class BarrioConsultado {
      +Barrio barrio
      +OrigenDato origen
      +Fiabilidad fiabilidad
    }
    class PreferenciaBarrioUsuario {
      +String barrioId
      +String nombreRespaldo
      +DateTime seleccionadoEl
    }
    class EstadoConsultaBarrio {
      <<sealed>>
    }
    BarrioConsultado --> Barrio
    EstadoConsultaBarrio --> BarrioConsultado : contiene 0..n
    PreferenciaBarrioUsuario ..> Barrio : referencia por id
```

---

## 1. `Barrio` (entidad de dominio)

Es un barrio del catálogo municipal. Es inmutable y solo se lee desde la app.

| Campo | Tipo Dart | Obligatorio | Origen Firestore | Reglas de validación |
|-------|-----------|-------------|------------------|----------------------|
| `id` | `String` | Sí | ID del documento | Slug estable (`^[a-z0-9-]+$`) que no cambia aunque se corrija el nombre |
| `nombreOficial` | `String` | Sí | `nombreOficial` | No vacío tras quitar espacios. Si falta, el documento se **descarta** y no se muestra |
| `parroquia` | `String?` | No | `parroquia` | Solo se muestra si existe y no está vacía; nunca se deduce |
| `nombresAlternativos` | `List<String>` | No (por defecto `[]`) | `nombresAlternativos` | Se ignoran los elementos vacíos o que no son texto; nunca se generan en el cliente (FR-003) |
| `estadoConfirmacion` | `EstadoConfirmacion` (`confirmado`, `noConfirmado`) | Sí | `estadoConfirmacion` (`"confirmado"` / `"no_confirmado"`) | Un valor ausente o desconocido se toma como `noConfirmado` |
| `fuente` | `String?` | Sí para el estado `vigente` | `fuente` | Si falta, la fiabilidad es `incompleto` |
| `actualizadoEl` | `DateTime?` | Sí para el estado `vigente` | `actualizadoEl` (`Timestamp`) | Si falta, la fiabilidad es `incompleto`. Una fecha más de 1 día en el futuro también da `incompleto` |
| `activo` | `bool` | Sí | `activo` | Las consultas filtran `activo == true`. Si el ID guardado no aparece, el barrio está **ya no vigente** (FR-005a) |

**Identidad y unicidad**: `id` es único en la colección `barrios`. Puede haber dos barrios con el mismo nombre si su parroquia es distinta; en ese caso la lista muestra la parroquia para distinguirlos.

## 2. Enumeraciones de procedencia (modelado obligatorio por la constitución)

### `OrigenDato`

| Valor | Significado | Cómo se determina |
|-------|-------------|-------------------|
| `servidor` | Dato recibido en esta sesión desde el catálogo municipal | `snapshot.metadata.isFromCache == false` |
| `cache` | Copia guardada en el dispositivo y mostrada sin confirmar con el servidor | `isFromCache == true` o respaldo tras un fallo o tiempo agotado |

> No hay valor `demo` en esta funcionalidad (FR-010). Las specs futuras (005) que lo agreguen deben usar un tipo distinto, para que el compilador impida mezclar simulación con datos reales.

### `Fiabilidad`

Se calcula con `evaluarFiabilidad(barrio, ahora)`, en este orden de prioridad:

| Prioridad | Valor | Condición | Texto visible (resumen) |
|-----------|-------|-----------|-------------------------|
| 1 | `incompleto` | Falta `fuente` o `actualizadoEl`, o la fecha está más de 1 día en el futuro | "Información incompleta o sin confirmar" |
| 2 | `noConfirmado` | `estadoConfirmacion == noConfirmado` | "Pendiente de confirmación municipal" |
| 3 | `vencido` | `ahora − actualizadoEl > 90 días` | "Información vencida: puede haber cambiado" |
| 4 | `vigente` | Ninguna de las anteriores | "Información municipal confirmada" |

El constructor `BarrioConsultado(barrio, origen, fiabilidad)` reúne las dos dimensiones. La interfaz **siempre** muestra ambas cuando corresponde, por ejemplo "Datos guardados sin conexión" junto con "Información vencida".

## 3. `PreferenciaBarrioUsuario` (persistencia local)

Se guarda solo en el dispositivo (`shared_preferences`, clave `ecoruta.barrio_activo.v1`). Ver el [contrato de preferencia local](./contracts/preferencia-local.md).

| Campo | Tipo | Regla |
|-------|------|-------|
| `barrioId` | `String` | Obligatorio y no vacío; si falta, la preferencia es ilegible y se descarta |
| `nombreRespaldo` | `String` | `nombreOficial` en el momento de elegir; se usa mientras carga el catálogo o en el aviso "ya no vigente" |
| `seleccionadoEl` | `DateTime` (ISO-8601 UTC) | Fecha local de la selección; **no** se usa como fecha de actualización del dato |

**Prohibido guardar**: coordenadas, dirección, historial de barrios ni identificadores de usuario o dispositivo (FR-012).

## 4. `EstadoConsultaBarrio` (clase sellada de estado de interfaz)

| Estado | Datos que contiene | Cuándo ocurre | Acción principal |
|--------|--------------------|---------------|------------------|
| `Cargando` | — | Consulta en curso (máximo 10 s) | — (anuncio accesible "Cargando barrios…") |
| `Disponible` | `List<BarrioConsultado>`, `OrigenDato origen` | Hay ≥ 1 barrio válido | Buscar o seleccionar |
| `CatalogoVacio` | `OrigenDato origen` | La consulta funcionó pero hay 0 barrios válidos | Reintentar |
| `SinConexionSinDatos` | — | Error `unavailable` y caché vacía | Reintentar |
| `Error` | `TipoError tipo` (`tiempoAgotado`, `servicio`) | Tiempo agotado u otro error, sin caché | Reintentar |

> Si hay un error pero la caché tiene datos, el estado es `Disponible` con `origen = cache` y se muestra el aviso "Datos guardados sin conexión" con "Reintentar" (historia 3, escenarios 1 y 3).

Estados del **resultado de búsqueda** (derivados, sin nueva consulta):

| Estado | Condición | Acción |
|--------|-----------|--------|
| `ConResultados` | ≥ 1 coincidencia | Seleccionar |
| `SinResultados` | 0 coincidencias con búsqueda no vacía | "Limpiar búsqueda" (sin sugerir barrios vecinos) |

## 5. `EstadoBarrioActivo` (clase sellada)

| Estado | Condición | Comportamiento |
|--------|-----------|----------------|
| `SinSeleccion` | No hay preferencia, o era ilegible y se descartó | Navega a la selección; las funciones que dependen del barrio quedan deshabilitadas (FR-002a) |
| `Resolviendo` | Hay preferencia y el catálogo está cargando | Muestra `nombreRespaldo` con el indicador "Cargando…" |
| `Activo` | `BarrioConsultado` encontrado en el catálogo (servidor o caché) | Ficha con nombre, parroquia, fuente, fecha e indicadores |
| `YaNoVigente` | El catálogo cargó (≥ 1 barrio) y el `barrioId` no aparece | Aviso "Barrio ya no vigente" con `nombreRespaldo`, **sin datos anteriores**; botón "Elegir otro barrio"; la preferencia **se conserva** (FR-005a) |
| `NoVerificable` | Hay preferencia, pero el catálogo está en `SinConexionSinDatos`, `Error` sin caché o `CatalogoVacio` (0 barrios válidos) | Muestra `nombreRespaldo` con el aviso "No pudimos verificar la información de tu barrio" y "Reintentar"; no muestra datos inventados ni marca `YaNoVigente` |

### Transiciones

```mermaid
stateDiagram-v2
    [*] --> SinSeleccion : sin preferencia / ilegible
    [*] --> Resolviendo : preferencia válida
    SinSeleccion --> Activo : persona elige barrio
    Resolviendo --> Activo : id encontrado
    Resolviendo --> YaNoVigente : catálogo cargado (≥ 1 barrio) sin el id
    Resolviendo --> NoVerificable : sin conexión sin caché / error / catálogo vacío
    NoVerificable --> Resolviendo : Reintentar
    YaNoVigente --> Activo : persona elige otro barrio (reemplaza preferencia)
    Activo --> Activo : persona cambia de barrio
```

## 6. Reglas transversales

- La fecha visible es siempre `actualizadoEl` del registro, con formato `d 'de' MMMM 'de' y` en español. Nunca se usa `DateTime.now()` como fecha del dato (FR-008).
- No se rellenan campos que faltan con valores por defecto visibles, como "Desconocido" en lugar de la parroquia: el campo simplemente no se muestra y se aplica la fiabilidad `incompleto` cuando corresponde (FR-009).
- La normalización para buscar (`normalizarTexto`) solo se usa para comparar; el texto que se muestra conserva tildes y mayúsculas oficiales.
