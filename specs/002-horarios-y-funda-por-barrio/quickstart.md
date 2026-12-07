# Quickstart y validación: Consulta de horarios y tipo de funda por barrio

**Feature**: `002-horarios-y-funda-por-barrio` | **Plan**: [plan.md](./plan.md)

Guía de comprobación sobre el proyecto Flutter + Firebase ya configurado en `001`. Ver detalles de esquema y textos en [data-model.md](./data-model.md) y [contracts/](./contracts/).

## 1. Semilla y reglas en emulador local

```powershell
# Terminal 1
firebase emulators:start --only firestore

# Terminal 2 (carga barrios y horarios de ejemplo solo contra el emulador)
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

## 3. Escenarios de validación manual (en teléfono o emulador, no en web)

Ejecuta `flutter run --dart-define=USAR_EMULADOR=true` con los datos semilla cargados.

| # | Escenario | Pasos | Resultado esperado | Requisitos |
|---|-----------|-------|--------------------|-----------|
| 1 | Próxima recolección y funda | Elegir `"San Sebastián"` y abrir pantalla principal | Muestra resumen `"Próxima recolección"` con funda (icono + texto + color), `"Horario estimado: ..."`, nota referencial, fuente oficial y `"Actualizado el ..."` en ≤ 15 s | FR-001, FR-002, FR-005, FR-006, SC-001, SC-002 |
| 2 | Calendario semanal diferenciado | Revisar sección `"Calendario semanal del barrio"` en `"San Sebastián"` | Lista ordenada por día y turno con distintas fundas según el día | FR-003 |
| 3 | Cambio limpio entre barrios | Cambiar a `"Jipiro"` y luego a `"La Pradera"` (sin documento en `horarios_barrio`) | Actualiza de inmediato al nuevo barrio; en `"La Pradera"` muestra `"Este barrio aún no tiene calendario de recolección publicado."`, nunca datos de `"San Sebastián"` | FR-004, FR-010, SC-003 |
| 4 | Sin conexión con caché | Consultar `"San Sebastián"`, activar modo avión, reabrir app | Muestra el calendario guardado con `"Datos guardados sin conexión"`, fuente y fecha originales, y botón `"Reintentar"` | FR-007, FR-008, SC-004 |
| 5 | Sin conexión sin caché | Cambiar a `"Jipiro"` (no consultado aún) en modo avión | Muestra `"No tienes conexión y aún no hay horarios guardados para este barrio."` + `"Reintentar"`, sin datos ficticios | FR-011, FR-012 |
| 6 | Timeout de 10 s | Pausar el emulador y reintentar | En ≤ 10 s muestra error accionable o caché identificada | FR-012 |
| 7 | Calendario vencido (>30 días) | Consultar `"Jipiro"` (semilla con `actualizadoEl` > 30 días) | Sigue mostrando `"Próxima recolección"` y calendario junto con `"Información vencida: puede haber cambiado"` | FR-009 |
| 8 | Datos no confirmados o parciales | Consultar `"Motupe Sector Norte"` (`no_confirmado`) y `"Daniel Álvarez Burneo"` (parcial sin hora/funda) | Turnos válidos visibles marcando `"Horario estimado no disponible"` / `"Funda pendiente de confirmación"` y aviso global correspondiente | FR-009 |
| 9 | Accesibilidad | Activar TalkBack/VoiceOver y texto al 200 % | Anuncia barrio, funda, carácter estimado y advertencias en orden lógico sin cortes | FR-013, FR-014, SC-005 |

## 4. Validación de `firestore.rules`

Las pruebas en `firebase/test/firestore.rules.test.js` verifican el [contrato de Firestore](./contracts/firestore-horarios.md):
- `get` en `/horarios_barrio/{barrioId}` permitido.
- `list` en `/horarios_barrio` denegado.
- Escrituras del cliente denegadas.
