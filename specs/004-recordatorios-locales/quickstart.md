# Quickstart y verificación nativa: Recordatorios locales configurables

**Feature**: `004-recordatorios-locales` | **Plan**: [plan.md](./plan.md)

Guía de comprobación sobre el proyecto Flutter + Firebase (`001` y `002`) y estrategia de verificación nativa real en emulador Android / dispositivo físico / simulador iOS (`FR-016`, `SC-007`). Ver [data-model.md](./data-model.md) y [contracts/](./contracts/).

---

## 1. Semilla de emulador Firestore (datos de `001` y `002`)

`004` no añade nuevas colecciones ni modifica `firestore.rules`, pero requiere barrios y horarios sembrados para probar casos reales (`vigente`, `vencido`, `no_confirmado`, `incompleto`, `sin publicar` y cambio de barrio):

```powershell
# Terminal 1
firebase emulators:start --only firestore

# Terminal 2
$env:FIRESTORE_EMULATOR_HOST="127.0.0.1:8080"; Push-Location firebase; npm run seed; Pop-Location
```

*(Verificar que el seed incluya al menos un barrio con horario `confirmado` y ventana horaria completa, un barrio `no_confirmado` o `incompleto`, y un barrio sin horario publicado o vencido `> 30 días`.)*

---

## 2. Compuertas automatizadas (obligatorias antes de cerrar la entrega)

```powershell
flutter pub get
dart format .
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
```

> **Advertencia constitucional (Principio III y `FR-016`)**: Ejecutar `flutter run -d chrome` (Flutter Web) sirve únicamente para revisar maquetación visual y textos. **NO valida** permisos del sistema operativo, apertura de ajustes ni programación o entrega real de notificaciones locales en segundo plano.

---

## 3. Estrategia obligatoria de verificación nativa real (Android Emulator / dispositivo físico / iOS Simulator)

### Preparación en emulador Android (API 33+ recomendado, p. ej. Pixel con Android 13/14/15)

1. Confirmar zona horaria del emulador en Loja (`America/Guayaquil`, ECT UTC-5) o validar que el aviso calculado corresponda exactamente a hora local de Loja.
2. Instalar en modo limpio para probar flujo de primera apertura:

```powershell
adb uninstall ec.gob.loja.ecoruta.ecoruta_loja
flutter run --dart-define=USAR_EMULADOR=true
```

### Preparación en simulador / dispositivo iOS (en macOS)

1. Verificar en `ios/Runner/AppDelegate.swift` la asignación `UNUserNotificationCenter.current().delegate = self`.
2. Al generar o actualizar `ios/Podfile` en macOS (`flutter build ios` / `pod install`), habilitar explícitamente la macro de permisos de notificaciones para `permission_handler` dentro del bloque `post_install`:

```ruby
target.build_configurations.each do |config|
  config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
    '$(inherited)',
    'PERMISSION_NOTIFICATIONS=1',
  ]
end
```

3. Ejecutar sobre simulador iOS o dispositivo físico (`flutter run --dart-define=USAR_EMULADOR=true`) verificando que la primera apertura no muestre el diálogo de `UNUserNotificationCenter` hasta pulsar `"Activar recordatorios"`.

### Matriz de pruebas nativas en dispositivo / emulador (`FR-016`, `SC-001`–`SC-007`)

| # | Escenario nativo real | Pasos de verificación | Evidencia esperada | Requisitos |
|---|-----------------------|-----------------------|--------------------|------------|
| 1 | Cero permisos al iniciar | Abrir app recién instalada, buscar `"San Sebastián"` y consultar horarios y guía | No aparece ningún diálogo de permiso de notificaciones hasta tocar `"Activar recordatorios"` | FR-008, SC-002 |
| 2 | Explicación previa + concesión *just-in-time* | En tarjeta resumen abrir `/recordatorios`, elegir `"30 minutos antes"`, tocar `"Activar recordatorios"` → leer diálogo explicativo → `"Continuar"` → `"Permitir"` en diálogo Android/iOS | Pasa a `"Recordatorios activos"` con próximo aviso y carácter referencial; `adb shell dumpsys notification` / `dumpsys alarm` refleja solicitud programada y tras reiniciar app persiste localmente | FR-003, FR-004, FR-005, FR-008, SC-001, SC-003 |
| 3 | Denegación y denegación permanente | En instalación limpia tocar activar → `"No permitir"` (repetir hasta bloqueo permanente en Android o desactivar en iOS), luego tocar `"Abrir ajustes del sistema"` | Muestra `"Permiso no concedido"` (icono + texto + color), nunca afirma alertas en segundo plano, muestra tarjeta visual de hora recomendada de preparación y abre Ajustes de la app | FR-009, SC-005, SC-007 |
| 4 | Revocación externa de permisos | Con recordatorios activos, ir a Ajustes de Android/iOS → desactivar notificaciones de `EcoRuta Loja` → volver a la app | Al regresar (`AppLifecycleState.resumed`), detecta permiso revocado, abandona `"Recordatorios activos"` y muestra `"Permiso no concedido"` + alternativa visual | FR-007.4, FR-009 |
| 5 | Entrega real en segundo plano / pantalla bloqueada | Configurar un turno de prueba en el emulador cuya hora menos anticipación ocurra en los próximos 2–3 minutos, enviar la app a segundo plano o bloquear pantalla y esperar el disparo | La notificación real aparece en la bandeja del SO mostrando barrio, funda, ventana estimada y nota referencial (sin usar temporizadores en memoria) | FR-004, FR-012, FR-016, SC-007 |
| 6 | Pausa, reprogramación y cancelación | Pulsar `"Pausar"`, comprobar limpieza de alarmas pendientes; pulsar `"Reanudar"`, comprobar nueva programación; pulsar `"Cancelar definitivamente"` | Cada transición actualiza de inmediato UI y alarmas pendientes del SO (`adb shell dumpsys alarm \| Select-String ecoruta`) | FR-006, SC-003, SC-007 |
| 7 | Reconciliación al cambiar de barrio | Con recordatorios activos en Barrio A, cambiar a Barrio B (programable) y luego a Barrio C (`no_confirmado` / sin publicar) | Cancela de inmediato alertas del Barrio A; reprograma para Barrio B mostrando aviso; detiene programación en Barrio C sin conservar alertas previas | FR-007.1, FR-010, SC-004 |
| 8 | Datos en caché / vencidos (>30 días) | Activar modo avión (caché) o consultar horario >30 días confirmado y abrir/programar recordatorios | Permite programar/mantener mostrando advertencia persistente `"Datos guardados sin conexión"` / `"Información vencida: puede haber cambiado"` + fuente, fecha original y `"Reintentar"` | FR-011, SC-005 |
| 9 | Accesibilidad en dispositivo real | Activar TalkBack (Android) o VoiceOver (iOS) + tamaño de texto máximo (200 %) en pantalla pequeña | Todos los controles miden `≥ 48 dp`, sin desbordes ni cortes y anuncian estados, fundas y carácter estimativo | FR-014, FR-015, SC-006 |
