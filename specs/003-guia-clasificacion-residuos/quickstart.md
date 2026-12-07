# Quickstart y validación: Guía oficial de clasificación de residuos por tipo de funda

**Feature**: `003-guia-clasificacion-residuos` | **Plan**: [plan.md](./plan.md)

Guía de comprobación sobre el proyecto Flutter + Firebase ya configurado en `001` y `002`. Ver detalles en [data-model.md](./data-model.md) y [contracts/](./contracts/).

## 1. Semilla y reglas en emulador local

```powershell
# Terminal 1
firebase emulators:start --only firestore

# Terminal 2 (carga barrios, horarios, guia_fundas y residuos_clasificados solo en el emulador)
$env:FIRESTORE_EMULATOR_HOST="127.0.0.1:8080"; Push-Location firebase; npm run seed; Pop-Location
```

## 2. Compuertas automáticas (obligatorias antes de cerrar la entrega)

```powershell
dart format .
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
firebase emulators:exec --only firestore "cd firebase && npm test"
```

*(Si el emulador ya está encendido en `127.0.0.1:8080`, correr el test de reglas con `$env:FIRESTORE_EMULATOR_HOST="127.0.0.1:8080"; Push-Location firebase; npm test; Pop-Location`.)*

## 3. Escenarios de validación manual (en emulador Android / iOS, no en web)

Ejecuta `flutter run --dart-define=USAR_EMULADOR=true` con la semilla cargada.

| # | Escenario | Pasos | Resultado esperado | Requisitos |
|---|-----------|-------|--------------------|-----------|
| 1 | Acceso general sin barrio elegido | En instalación limpia abrir `"Elige tu barrio"` y tocar `"Guía oficial de residuos"` | Abre `/guia-residuos` sin exigir elegir barrio, cuenta ni GPS; muestra fundas verde, azul, negra y manejo especial con fuente y fecha | FR-001, FR-002, SC-001, SC-002 |
| 2 | Acceso contextual desde `002` | Seleccionar `"San Sebastián"` y tocar la funda en `"Próxima recolección"` (ej. `"Funda negra (no aprovechables)"` o un turno azul) | Abre `/guia-residuos` con esa categoría desplegada automáticamente mostrando listas `"Sí va"` y `"No va"` | FR-001, FR-002, SC-001 |
| 3 | Búsqueda tolerante | En el buscador escribir `"  cascaras "` y luego `"botella plastica"` y `"carton grasa"` | Encuentra cada coincidencia oficial mostrando funda (icono + texto + color), nota de preparación si aplica, fuente y fecha | FR-003, SC-001, SC-002 |
| 4 | Manejo especial | Explorar la sección `"Manejo especial (no en fundas domiciliarias)"` o buscar `"pilas"` | Advierte manejo especial con icono + texto + color ámbar sin asignarlo a ninguna funda común | FR-004, SC-002 |
| 5 | Sin clasificación confirmada / `no_confirmado` | Buscar `"termo roto"` (inexistente) y buscar un residuo/categoría sembrado como `no_confirmado` | Para inexistente indica que no hay clasificación confirmada; para `no_confirmado` muestra `"Pendiente de confirmación municipal"` **ocultando** funda asignada y listas categóricas | FR-006, SC-003 |
| 6 | Sin conexión con caché | Abrir la guía con emulador activo, activar modo avión y reabrir `/guia-residuos` y buscar un residuo | Muestra categorías y resultados guardados con `"Datos guardados sin conexión"`, fuente y fecha originales, y `"Reintentar"` | FR-007, FR-008, SC-004 |
| 7 | Sin conexión sin caché | Borrar datos de la app, activar modo avión y abrir la guía | Muestra `"No tienes conexión y aún no hay guía de residuos guardada en tu teléfono."` + `"Reintentar"`, sin ejemplos ficticios | FR-010, FR-011 |
| 8 | Datos vencidos (>90 días) e incompletos | Consultar categoría o ítem sembrado con >90 días o sin `fuente`/`actualizadoEl` | Mantiene visible la guía válida con `"Información vencida: puede haber cambiado"` o `"Información incompleta o sin confirmar"` sin inventar fechas | FR-007, FR-009, SC-004 |
| 9 | Accesibilidad | Activar TalkBack/VoiceOver y texto al 200 %; recorrer buscador, tarjetas y navegación desde `002` | Todo enfocable (`≥ 48 dp`), anunciado con estado expandido y sin desbordes ni cortes | FR-012, FR-013, SC-005 |

## 4. Validación de `firestore.rules`

Las pruebas en `firebase/test/firestore.rules.test.js` verifican el [contrato de Firestore](./contracts/firestore-guia-residuos.md):
- `get` y `list` públicos permitidos en `/guia_fundas` y `/residuos_clasificados`.
- Escrituras del cliente denegadas en ambas colecciones.
