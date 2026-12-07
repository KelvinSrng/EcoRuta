# Contrato: Colección `estados_recorrido` en Cloud Firestore

**Feature**: `005-estado-recorrido-y-simulacion` | **Consumidor**: app ciudadana EcoRuta Loja (solo lectura) | **Productor**: publicación institucional externa (fuera de la app)

## Ruta

`/estados_recorrido/{barrioId}`

- `barrioId`: debe coincidir exactamente con el identificador del barrio en `/barrios/{barrioId}` (`001`).
- Aislamiento de simulaciones: la app ciudadana y el modo `"Simulación (Demo)"` tienen prohibido escribir en esta colección.

## Esquema del documento

| Campo | Tipo Firestore | Obligatorio (Q3) | Ejemplo | Notas |
|-------|----------------|------------------|---------|-------|
| `barrioId` | `string` | Sí | `"san-sebastian"` | Mismo ID del barrio en `/barrios/{barrioId}` |
| `estadoOperativo` | `string` | Sí | `"en_recorrido"` | Valores válidos: `"proximo_a_iniciar"`, `"en_recorrido"`, `"completado"`, `"con_novedad"`, `"sin_seguimiento_en_vivo"` |
| `estadoConfirmacion` | `string` | Sí | `"confirmado"` | Valores: `"confirmado"` o `"no_confirmado"` |
| `fuente` | `string` | Sí* | `"Municipio de Loja – Dirección de Higiene"` | *Si falta o está vacío → `"Información incompleta o sin confirmar"` |
| `actualizadoEl` | `timestamp` | Sí* | `2026-12-03T19:30:00Z` | *Si falta o excede `ahora + 15 min` → `"Información incompleta o sin confirmar"` |
| `validoHasta` | `timestamp` | No | `2026-12-03T21:00:00Z` | Si existe y es anterior a `actualizadoEl + 2 h`, adelanta el umbral de vencimiento |
| `activo` | `boolean` | Sí | `true` | `false` = publicación retirada o inactiva (tratar como ausencia de publicación) |
| `tramoActual` | `string` | No | `"Av. Universitaria y 10 de Agosto"` | Breve tramo oficial publicado; si falta, no invalida el reporte |
| `nombreFunda` | `string` | No | `"Funda verde (orgánicos)"` | Si falta en el reporte, puede apoyarse en el turno confirmado de `002` |
| `claveColorFunda` | `string` | No | `"verde"` | `"verde"`, `"azul"`, `"negra"`, `"blanca"`, `"gris"`, `"otra"` |
| `horaEstimadaInicio` | `string` | No | `"14:30"` | Formato 24 h `"HH:mm"`. Siempre tratada como estimación referencial |
| `horaEstimadaFin` | `string` | No | `"15:15"` | Opcional; si existe, debe ser ≥ `horaEstimadaInicio` |
| `notaEstimacion` | `string` | No | `"Sujeto a tráfico y lluvia"` | Aclaración operativa opcional sobre la estimación |

## Consulta que realiza la app

```text
collection('estados_recorrido').doc(barrioId)
  get(source: server) con timeout 10 s
    → si !exists o !activo: RecorridoSinSeguimientoPublicado
    → si estadoOperativo == 'sin_seguimiento_en_vivo': RecorridoSinSeguimientoPublicado (conservando origen, fiabilidad y metadatos si constan)
    → si existe y activo == true: RecorridoPublicadoDisponible(origen: isFromCache ? cache : servidor, fiabilidad)
    → si falla (timeout / unavailable / error): get(source: cache)
        → si cache tiene documento válido: RecorridoPublicadoDisponible(origen: cache, fiabilidad)
        → si cache vacía y error == unavailable: RecorridoSinConexionSinDatos
        → si cache vacía y otro error/timeout: RecorridoError(tipo)
```

- Lectura puntual por identificador de barrio; no requiere índices en `firestore.indexes.json`.

## Reglas de seguridad (`firestore.rules`)

| Operación | Ruta | Resultado esperado |
|-----------|------|--------------------|
| `get` sin autenticación | `/estados_recorrido/{barrioId}` | ✅ Permitido |
| `list` desde el cliente | `/estados_recorrido` | ❌ Denegado (solo lectura puntual por barrio activo) |
| `create` / `update` / `delete` desde el cliente | `/estados_recorrido/{barrioId}` | ❌ Denegado |

```text
match /estados_recorrido/{barrioId} {
  allow get: if true;
  allow list, write: if false;
}
```

## Semilla local para emulador (`firebase/seed/`)

- Los documentos de ejemplo en `firebase/seed/estados_recorrido.seed.json` usan `fuente: "Dato de ejemplo (emulador)"` y cubren:
  - Barrio con estado vigente (`en_recorrido`, actualizado dentro de las últimas 2 horas),
  - Barrio con estado vencido (`> 2 horas`),
  - Barrio con estado `no_confirmado`,
  - Barrio con estado `incompleto` (sin `fuente` o sin `actualizadoEl`),
  - Barrio sin documento publicado en `estados_recorrido` (para verificar `"Sin seguimiento en tiempo real publicado"`).
