# Contrato: Colecciones `guia_fundas` y `residuos_clasificados` en Cloud Firestore

**Feature**: `003-guia-clasificacion-residuos` | **Consumidor**: app ciudadana EcoRuta Loja (solo lectura) | **Productor**: carga administrativa municipal (fuera de la app)

## 1. Colección `/guia_fundas/{fundaId}`

Contiene las categorías oficiales de fundas (y opcionalmente la categoría de manejo especial) vigentes en Loja.

| Campo | Tipo Firestore | Obligatorio | Ejemplo | Notas |
|-------|----------------|-------------|---------|-------|
| `nombreFunda` | string | Sí | `"Funda verde (orgánicos)"` | Nombre oficial visible |
| `claveColorFunda` | string | No | `"verde"` | `"verde"`, `"azul"`, `"negra"`, `"blanca"`, `"gris"`, `"especial"`, `"otra"` |
| `esManejoEspecial` | boolean | No | `false` | `true` para categoría `"Manejo especial (no en fundas domiciliarias)"` |
| `orden` | integer | No | `1` | Orden de despliegue en la guía |
| `resumen` | string | No | `"Residuos biodegradables de cocina y jardín."` | Descripción breve |
| `residuosIncluidos` | array<string> | Sí* | `["Cáscaras de frutas y verduras", "Restos de café"]` | Lista `"Sí va"` (*si falta en categoría confirmada, marca `incompleto`) |
| `residuosExcluidos` | array<string> | Sí* | `["Pañales desechables", "Botellas plásticas"]` | Lista `"No va"` |
| `indicaciones` | string | No | `"Escurrir líquidos antes de cerrar la funda."` | Recomendación operativa oficial |
| `estadoConfirmacion` | string | Sí | `"confirmado"` | `"confirmado"` o `"no_confirmado"` |
| `fuente` | string | Sí* | `"Municipio de Loja – Dirección de Higiene 2026"` | *Si falta, `"Información incompleta o sin confirmar"` |
| `actualizadoEl` | timestamp | Sí* | `2026-11-20T12:00:00Z` | *Umbral de vigencia: 90 días |
| `activo` | boolean | Sí | `true` | `false` = oculta categoría |

## 2. Colección `/residuos_clasificados/{residuoId}`

Contiene los residuos cotidianos consultables mediante el buscador de la guía.

| Campo | Tipo Firestore | Obligatorio | Ejemplo | Notas |
|-------|----------------|-------------|---------|-------|
| `nombre` | string | Sí | `"Botella plástica (PET)"` | Nombre oficial mostrado |
| `palabrasClave` | array<string> | No | `["envase", "plastico", "agua", "cola"]` | Términos cotidianos registrados oficialmente |
| `disposicion` | string | Sí | `"en_funda"` | `"en_funda"`, `"manejo_especial"`, `"sin_confirmacion"` |
| `guiaFundaId` | string | No | `"azul"` | ID de documento en `guia_fundas` si aplica |
| `nombreFunda` | string | No* | `"Funda azul (reciclables)"` | *Obligatorio en `en_funda` confirmado si no enlaza categoría |
| `claveColorFunda` | string | No | `"azul"` | Apoyo visual en resultados de búsqueda |
| `nota` | string | No | `"Vaciar, aplastar y mantener limpia y seca."` | Aclaración oficial |
| `estadoConfirmacion` | string | Sí | `"confirmado"` | `"confirmado"` o `"no_confirmado"` |
| `fuente` | string | Sí* | `"Municipio de Loja – Dirección de Higiene 2026"` | *Si falta, `"Información incompleta o sin confirmar"` |
| `actualizadoEl` | timestamp | Sí* | `2026-11-20T12:00:00Z` | *Umbral de vigencia: 90 días |
| `activo` | boolean | Sí | `true` | `false` = excluido del buscador |

## 3. Consulta que realiza la app

```text
Future.wait([
  collection('guia_fundas').where('activo', isEqualTo: true).get(source: server),
  collection('residuos_clasificados').where('activo', isEqualTo: true).get(source: server),
]).timeout(10 s)
  → si hay al menos una categoría o residuo: GuiaDisponible(origen: isFromCache ? cache : servidor)
  → si el servidor confirma 0 registros válidos en ambas: GuiaCatalogoVacio(origen: servidor)
  → si falla (timeout / unavailable / error): consultar ambas con source: cache
```

## 4. Reglas de seguridad (extensión de `firestore.rules`)

| Operación | Ruta | Resultado esperado |
|-----------|------|--------------------|
| `get`, `list` sin autenticación | `/guia_fundas/{fundaId}` | ✅ Permitido |
| `create` / `update` / `delete` desde cliente | `/guia_fundas/{fundaId}` | ❌ Denegado |
| `get`, `list` sin autenticación | `/residuos_clasificados/{residuoId}` | ✅ Permitido |
| `create` / `update` / `delete` desde cliente | `/residuos_clasificados/{residuoId}` | ❌ Denegado |

```text
match /guia_fundas/{fundaId} {
  allow get, list: if true;
  allow write: if false;
}

match /residuos_clasificados/{residuoId} {
  allow get, list: if true;
  allow write: if false;
}
```

## 5. Responsabilidades del productor

- Nunca incluir instrucciones categóricas en registros con `estadoConfirmacion == "no_confirmado"` sin mantener marcado el estado pendiente.
- Mantener los datos de ejemplo exclusivamente en `firebase/seed/guia_fundas.seed.json` y `firebase/seed/residuos_clasificados.seed.json`.
- Actualizar `actualizadoEl` dentro de ciclos ≤ 90 días al validar la vigencia municipal de las reglas.
