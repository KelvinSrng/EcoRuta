# Contrato: Colección `horarios_barrio` en Cloud Firestore

**Feature**: `002-horarios-y-funda-por-barrio` | **Consumidor**: app ciudadana EcoRuta Loja (solo lectura) | **Productor**: carga administrativa municipal (fuera de la app)

## Ruta

`/horarios_barrio/{barrioId}`

- `barrioId`: debe coincidir exactamente con el identificador de `/barrios/{barrioId}` de la spec `001`.

## Esquema del documento

| Campo | Tipo Firestore | Obligatorio | Ejemplo | Notas |
|-------|----------------|-------------|---------|-------|
| `barrioId` | string | Sí | `"san-sebastian"` | Mismo ID del barrio en `/barrios/{barrioId}` |
| `turnos` | array<map> | Sí | Ver abajo | Lista de turnos semanales del barrio |
| `estadoConfirmacion` | string | Sí | `"confirmado"` | Valores: `"confirmado"` o `"no_confirmado"` |
| `fuente` | string | Sí* | `"Municipio de Loja – Dirección de Higiene 2026"` | *Si falta, la app muestra `"Información incompleta o sin confirmar"` |
| `actualizadoEl` | timestamp | Sí* | `2026-11-18T12:00:00Z` | *Si falta, la app muestra `"Información incompleta o sin confirmar"` |
| `activo` | boolean | Sí | `true` | `false` = calendario retirado o suspendido |

### Estructura de cada elemento en `turnos[]`

| Campo | Tipo | Obligatorio | Ejemplo | Notas |
|-------|------|-------------|---------|-------|
| `diaSemana` | int | Sí | `1` | `1` = Lunes ... `7` = Domingo |
| `horaInicio` | string | No | `"07:00"` | Formato 24 h `"HH:mm"`. Si falta, `"Horario estimado no disponible"` |
| `horaFin` | string | No | `"09:00"` | Formato 24 h `"HH:mm"`, ≥ `horaInicio` |
| `nombreFunda` | string | No* | `"Funda verde (orgánicos)"` | *Si falta, `"Funda pendiente de confirmación"` |
| `claveColorFunda` | string | No | `"verde"` | `"verde"`, `"azul"`, `"negra"`, `"blanca"`, `"gris"`, `"otra"` |
| `nota` | string | No | `"Sacar 15 minutos antes"` | Aclaración operativa breve |

## Consulta que realiza la app

```text
collection('horarios_barrio').doc(barrioId)
  get(source: server) con timeout 10 s
    → si existe y activo == true: HorarioDisponible(origen: isFromCache ? cache : servidor)
    → si servidor confirma !exists o !activo: HorarioSinPublicar
    → si falla (timeout / unavailable / error): get(source: cache)
```

- Lectura directa por clave de documento; no requiere índice compuesto ni listado de otros barrios.

## Reglas de seguridad (extensión de `firestore.rules`)

| Operación | Ruta | Resultado esperado |
|-----------|------|--------------------|
| `get` sin autenticación | `/horarios_barrio/{barrioId}` | ✅ Permitido |
| `list` desde el cliente | `/horarios_barrio` | ❌ Denegado (solo lectura puntual por barrio elegido) |
| `create` / `update` / `delete` desde el cliente | `/horarios_barrio/{barrioId}` | ❌ Denegado |

```text
match /horarios_barrio/{barrioId} {
  allow get: if true;
  allow list, write: if false;
}
```

## Responsabilidades del productor

- No copiar automáticamente horarios de un barrio a otro sin verificación municipal.
- Actualizar `actualizadoEl` dentro de cada ciclo ≤ 30 días tras confirmar vigencia.
- Mantener los datos de ejemplo exclusivamente en `firebase/seed/horarios.seed.json`.
