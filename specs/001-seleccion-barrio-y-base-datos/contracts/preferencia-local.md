# Contrato: Preferencia local de barrio activo

**Feature**: `001-seleccion-barrio-y-base-datos` | **Almacenamiento**: `shared_preferences` (solo dispositivo) | **Interfaz Dart**: `PreferenciaBarrioStore`

## Clave y formato

- **Clave**: `ecoruta.barrio_activo.v1`
- **Valor**: string JSON

```json
{
  "barrioId": "san-sebastian",
  "nombreRespaldo": "San Sebastián",
  "seleccionadoEl": "2026-11-26T18:30:00.000Z"
}
```

## Operaciones de `PreferenciaBarrioStore`

| Operación | Firma conceptual | Comportamiento |
|-----------|------------------|----------------|
| Leer | `Future<PreferenciaBarrioUsuario?> leer()` | `null` si no existe. Si el JSON es inválido o no tiene `barrioId`, **borra la clave** y devuelve `null` |
| Guardar | `Future<void> guardar(PreferenciaBarrioUsuario p)` | Sobrescribe la clave en una sola escritura |
| Borrar | `Future<void> borrar()` | Elimina la clave. **No** se llama automáticamente cuando el barrio queda "ya no vigente" (FR-005a) |

## Reglas

- Solo se guardan los tres campos indicados. Están prohibidos coordenadas, direcciones, historial y cualquier identificador personal o de dispositivo (FR-012, Principio IV).
- La preferencia nunca se sincroniza con Firestore ni con otro servicio.
- Un cambio de formato incompatible requiere una nueva clave (`.v2`) y migrar o descartar la anterior de forma segura.
