# Contrato: Colección `barrios` en Cloud Firestore

**Feature**: `001-seleccion-barrio-y-base-datos` | **Consumidor**: app ciudadana EcoRuta Loja (solo lectura) | **Productor**: carga administrativa municipal (fuera de la app)

## Ruta

`/barrios/{barrioId}`

- `barrioId`: slug estable en minúsculas, por ejemplo `san-sebastian` o `jipiro`.

## Esquema del documento

| Campo | Tipo Firestore | Obligatorio | Ejemplo | Notas |
|-------|----------------|-------------|---------|-------|
| `nombreOficial` | string | Sí | `"San Sebastián"` | Con tildes y mayúsculas oficiales |
| `parroquia` | string | No | `"San Sebastián"` | Parroquia urbana o sector de referencia |
| `nombresAlternativos` | array<string> | No | `["Barrio San Sebas"]` | Solo nombres que consten en la fuente oficial |
| `estadoConfirmacion` | string | Sí | `"confirmado"` | Valores: `"confirmado"` o `"no_confirmado"` |
| `fuente` | string | Sí* | `"Municipio de Loja – Dirección de Higiene, catastro de barrios 2026"` | *Si falta, la app muestra "Información incompleta" |
| `actualizadoEl` | timestamp | Sí* | `2026-11-10T00:00:00Z` | *Si falta, la app muestra "Información incompleta" |
| `activo` | boolean | Sí | `true` | `false` = barrio retirado. No se borra el documento |

## Consulta que realiza la app

```text
collection('barrios').where('activo', '==', true)
  get(source: server) con timeout 10 s → si falla: get(source: cache)
```

- No necesita índice compuesto (es un filtro de igualdad sobre un solo campo).
- El orden alfabético se aplica en el cliente con la normalización de búsqueda.

## Reglas de seguridad (contrato de `firestore.rules`)

| Operación | Ruta | Resultado esperado |
|-----------|------|--------------------|
| `get` / `list` sin autenticación | `/barrios/{id}` | ✅ Permitido |
| `create` / `update` / `delete` desde el cliente | `/barrios/{id}` | ❌ Denegado |
| Cualquier operación | Cualquier otra ruta | ❌ Denegado |

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /barrios/{barrioId} {
      allow get, list: if true;
      allow write: if false;
    }
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

## Responsabilidades del productor (fuera de la app)

- Cargar los datos solo con credenciales administrativas (consola de Firebase o script admin). **Nunca** se incluyen claves de servicio en el repositorio de la app.
- Actualizar `actualizadoEl` cada vez que se verifique el registro con la fuente municipal.
- Retirar un barrio con `activo: false`, no borrándolo.
- No cargar datos de ejemplo en el proyecto de producción. Los datos semilla viven solo en el emulador (`firebase/seed/`).

## Compatibilidad

- Se aceptan campos nuevos opcionales sin romper la app; el mapeador ignora los campos desconocidos.
- Renombrar o eliminar un campo obligatorio requiere actualizar este contrato y el mapeador en la misma entrega.
