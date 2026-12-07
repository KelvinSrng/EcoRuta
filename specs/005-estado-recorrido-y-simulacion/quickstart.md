# Quickstart y verificación: Estado del recorrido del camión recolector y modo de simulación

**Feature**: `005-estado-recorrido-y-simulacion` | **Plan**: [plan.md](./plan.md)

Guía de comprobación integral para la quinta especificación del MVP de EcoRuta Loja (`FR-015`, `FR-016`, `SC-001`–`SC-006`). Ver [data-model.md](./data-model.md) y [contracts/](./contracts/).

---

## 1. Compuertas automatizadas en Flutter/Dart

```powershell
flutter pub get
dart format .
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
```

- Cubre análisis estático estricto (`strict-casts`, `strict-inference`, `strict-raw-types`), pruebas unitarias de dominio (`evaluarFiabilidadRecorrido`, mapper, repositorio, controladores real y simulación), pruebas de widgets (los 10 estados reales, etiqueta persistente `"Simulación / Demo / Dato de ejemplo"`, controles `Iniciar/Pausar/Reanudar/Reiniciar/paso manual` y aislamiento frente a `001`–`004`) y pruebas de accesibilidad a `320×640` con `textScaler: 2.0`.

---

## 2. Validación de reglas de seguridad (`firestore.rules`) y semilla en Firebase Local Emulator Suite

### 2.1 Pruebas unitarias de `firestore.rules`

```powershell
# Terminal 1: iniciar emulador de Firestore
firebase emulators:start --only firestore

# Terminal 2: ejecutar suite de reglas (incluye /estados_recorrido/{barrioId})
Push-Location firebase
npm test
Pop-Location
```

Resultado esperado:
- ✅ `get` anónimo permitido en `/estados_recorrido/{barrioId}`.
- ❌ `list` denegado en `/estados_recorrido`.
- ❌ `set` / `update` / `delete` denegados para usuarios anónimos y autenticados en `/estados_recorrido/{barrioId}`.

### 2.2 Semilla local y flujo end-to-end en emulador

```powershell
$env:FIRESTORE_EMULATOR_HOST="127.0.0.1:8080"
Push-Location firebase
npm run seed
Pop-Location
```

*(Opcional en emulador móvil/Android)*:

```powershell
flutter run --dart-define=USAR_EMULADOR=true
```

---

## 3. Matriz rápida de verificación funcional

| # | Escenario | Verificación esperada | Requisitos |
|---|-----------|-----------------------|------------|
| 1 | Estado en vivo confirmado | Barrio activo con publicación `< 2 h` muestra estado operativo, fuente, fecha y hora en ECT (UTC-5) y nota referencial si hay hora estimada | FR-002, FR-003, SC-001 |
| 2 | Ausencia real de seguimiento | Barrio sin documento o con `sin_seguimiento_en_vivo` muestra `"Sin seguimiento en tiempo real publicado"`, referencia de `002`, `"Reintentar"` y acceso a demo | FR-006.9, FR-007, SC-002 |
| 3 | Caché offline y vencimiento (`> 2 h`) | Sin red con caché previa muestra `"Datos guardados sin conexión"` con fecha/hora original; si supera 2 h combina `"Información vencida: puede haber cambiado"` | FR-006.3, FR-006.5, SC-002 |
| 4 | Incompleto / No confirmado / Error / Sin barrio | Cada condición muestra su badge multimodal (`icono + texto + color`) y acción útil sin inventar posiciones | FR-006, SC-002 |
| 5 | Simulación interactiva y reinicio limpio | Selector `"Simulación (Demo)"` funciona incluso sin barrio ni red; muestra etiqueta persistente `"Simulación · Demo · Dato de ejemplo"`; `Iniciar`, `Pausar`, `Reanudar`, `Reiniciar` y pasos manuales operan determinísticamente | FR-008–FR-010, SC-003 |
| 6 | Aislamiento estricto y privacidad | Cero escrituras en Firestore, cero alteración de `001`–`004`, cero diálogos de cuenta/GPS/notificaciones del SO | FR-011, FR-012, SC-003, SC-004 |
| 7 | Accesibilidad en `320×640` al `200%` | Controles ≥ `48×48 dp`, `SafeArea`, sin desbordes ni recortes, `Semantics` y `liveRegion` claros | FR-013, FR-014, SC-005 |
