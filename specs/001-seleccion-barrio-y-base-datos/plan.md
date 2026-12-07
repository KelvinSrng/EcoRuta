# Implementation Plan: Selección manual de barrio de Loja y base de consulta ciudadana con trazabilidad de datos

**Branch**: `001-seleccion-barrio-y-base-datos` | **Date**: 2026-11-26 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-seleccion-barrio-y-base-datos/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command. See `.specify/templates/plan-template.md` for the execution workflow.

## Summary

Esta funcionalidad crea la base técnica de EcoRuta Loja en **Flutter + Dart** y la primera función para la ciudadanía. La persona busca su barrio en un catálogo municipal guardado en **Cloud Firestore** y lo elige a mano, sin cuenta y sin GPS. La app recuerda el barrio en el teléfono (`shared_preferences`) y siempre muestra la fuente, la fecha de actualización, si los datos vienen de la caché offline y si están vencidos (90 días), no confirmados o incompletos.

Enfoque técnico:
- Se consulta primero al servidor, con 10 s como máximo, y si falla se usa la caché de Firestore.
- La búsqueda se hace en el teléfono, sin tildes ni mayúsculas, por nombre oficial, parroquia y nombres alternativos.
- El dominio usa tipos que separan `OrigenDato` y `Fiabilidad`.
- `firestore.rules` permite solo lectura.
- Hay estados de interfaz explícitos y accesibles en español de Loja.

El detalle de cada decisión está en [research.md](./research.md).

## Technical Context

**Language/Version**: Dart ≥ 3.5 (*sound null safety*) con Flutter estable ≥ 3.24

**Primary Dependencies**:
- App: `firebase_core`, `cloud_firestore`, `shared_preferences`, `flutter_riverpod`, `intl`, `flutter_localizations` (SDK)
- Desarrollo: `flutter_lints`, `fake_cloud_firestore`, `mocktail`, `integration_test` (SDK)
- Reglas de seguridad: `@firebase/rules-unit-testing` (Node, solo en `firebase/test/`)

**Storage**: Cloud Firestore (colección `barrios`, solo lectura en el cliente, persistencia offline activada) y `shared_preferences` (clave `ecoruta.barrio_activo.v1`)

**Testing**: `flutter test` (unitarias y de widgets), `integration_test` (flujo en emulador o dispositivo), Firebase Local Emulator Suite + `@firebase/rules-unit-testing` (reglas)

**Target Platform**: Android 7.0+ (API 24) e iOS 13+. Flutter Web solo para ver el diseño, no para validar.

**Project Type**: App móvil (Flutter) con backend gestionado (Firebase Cloud Firestore)

**Performance Goals**: Lista de barrios visible en ≤ 3 s con conexión normal (p95); búsqueda en memoria en < 100 ms por tecla con ≤ 500 barrios; desplazamiento a 60 fps

**Constraints**: Espera máxima de 10 s antes de pasar a error o caché; funciona sin conexión con caché; sin cuenta, sin GPS y sin Analytics/Crashlytics; textos en español; áreas táctiles ≥ 48×48 dp; texto legible con escala 2.0

**Scale/Scope**: Hasta unos 500 barrios en el catálogo; 2 pantallas (selección y barrio activo); 1 colección Firestore; 1 preferencia local

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| # | Compuerta (Constitución v2.1.0) | Cómo la cumple este plan | Pre-diseño | Post-diseño |
|---|---------------------------------|---------------------------|------------|-------------|
| I | Móvil primero, accesibilidad, español local | Selección manual sin GPS; `Semantics` + `liveRegion`; áreas ≥ 48 dp; `SafeArea`; textos en `textos_es.dart`; prueba con `textScaler` 2.0 ([ui-estados.md](./contracts/ui-estados.md)) | ✅ | ✅ |
| II | Verificabilidad y trazabilidad | `BarrioConsultado` con `OrigenDato` + `Fiabilidad`; `fuente` y `actualizadoEl` siempre visibles; origen tomado de `metadata.isFromCache`; nunca la fecha del teléfono ([data-model.md](./data-model.md)) | ✅ | ✅ |
| III | Aislamiento de simulaciones | Esta funcionalidad no tiene modo demo (FR-010); los datos semilla viven solo en el emulador con `fuente` "Dato de ejemplo (emulador)"; `OrigenDato` no tiene valor `demo` | ✅ | ✅ |
| IV | Privacidad y permisos | Sin cuenta ni permiso de ubicación; la preferencia solo guarda `barrioId`, `nombreRespaldo` y `seleccionadoEl` en el dispositivo ([preferencia-local.md](./contracts/preferencia-local.md)) | ✅ | ✅ |
| V | Guía contextualizada por barrio | No se deducen datos de barrios vecinos; la búsqueda sin resultados no sugiere barrios cercanos; los nombres alternativos salen solo de la fuente oficial | ✅ | ✅ |
| VI | Experiencia predecible y resiliente | Estados explícitos `Cargando`, `Disponible(cache)`, `SinConexionSinDatos`, `Error`, `CatalogoVacio`, `YaNoVigente`, `NoVerificable`, cada uno con su acción; icono + texto + color | ✅ | ✅ |
| VII | Simplicidad y arquitectura tipada | Solo se usa Firestore (sin Auth, Functions, Analytics ni Crashlytics); búsqueda propia sin servicios extra; capas separadas `domain` / `data` / `application` / `presentation`; repositorio Firestore separado de la preferencia local | ✅ | ✅ |
| Stack | Flutter + Dart estricto, Firestore, `firestore.rules`, sin secretos | `analysis_options.yaml` estricto; reglas de solo lectura; `firebase_options.dart` sin claves administrativas; la carga de datos va fuera de la app | ✅ | ✅ |
| Workflow | Compuertas de calidad | `flutter analyze`, `dart format`, `flutter test`, reglas probadas en el emulador y validación en dispositivo ([quickstart.md](./quickstart.md)) | ✅ | ✅ |
| Alcance MVP | Spec 001 del mapa de 5 specs | Solo incluye la selección de barrio y la base de datos; excluye 002–005 (FR-016) | ✅ | ✅ |

**Resultado**: ✅ Se cumplen todas las compuertas. No hay violaciones que justificar.

## Project Structure

### Documentation (this feature)

```text
specs/001-seleccion-barrio-y-base-datos/
├── plan.md              # This file (/speckit-plan command output)
├── research.md          # Phase 0 output (/speckit-plan command)
├── data-model.md        # Phase 1 output (/speckit-plan command)
├── quickstart.md        # Phase 1 output (/speckit-plan command)
├── contracts/           # Phase 1 output (/speckit-plan command)
│   ├── firestore-barrios.md
│   ├── preferencia-local.md
│   └── ui-estados.md
├── checklists/
│   └── requirements.md
└── tasks.md             # Phase 2 output (/speckit-tasks command - NOT created by /speckit-plan)
```

### Source Code (repository root)

```text
pubspec.yaml
analysis_options.yaml
firebase.json
firestore.rules
firestore.indexes.json

lib/
├── main.dart                         # Inicializa Firebase (+ emulador si USAR_EMULADOR) y ProviderScope
├── app.dart                          # MaterialApp, locale es_EC, rutas, tema
├── firebase_options.dart             # Generado por FlutterFire (sin secretos de servidor)
├── core/
│   ├── textos/textos_es.dart         # Todos los textos visibles en español
│   ├── texto/normalizar_texto.dart   # Normalización para buscar (sin tildes ni mayúsculas)
│   ├── fecha/formato_fecha.dart      # "d de MMMM de y"
│   ├── reloj/reloj.dart              # Reloj inyectable para las reglas de vigencia
│   └── tema/tema_app.dart            # Colores, contraste, tamaños táctiles
└── features/
    └── barrios/
        ├── domain/
        │   ├── barrio.dart
        │   ├── origen_dato.dart
        │   ├── fiabilidad.dart                # evaluarFiabilidad(barrio, ahora)
        │   ├── barrio_consultado.dart
        │   ├── preferencia_barrio_usuario.dart
        │   ├── estado_consulta_barrio.dart    # clase sellada
        │   ├── estado_barrio_activo.dart      # clase sellada
        │   ├── buscador_barrios.dart          # filtro puro por nombre, parroquia y alternativos
        │   ├── catalogo_barrios_repository.dart   # interfaz
        │   └── preferencia_barrio_store.dart      # interfaz
        ├── data/
        │   ├── barrio_firestore_mapper.dart
        │   ├── catalogo_barrios_firestore.dart    # servidor → timeout 10 s → caché
        │   └── preferencia_barrio_shared_prefs.dart
        ├── application/
        │   ├── providers.dart
        │   ├── catalogo_barrios_controller.dart
        │   └── barrio_activo_controller.dart
        └── presentation/
            ├── seleccion_barrio_screen.dart
            ├── barrio_activo_screen.dart
            └── widgets/
                ├── indicador_estado_dato.dart
                ├── item_barrio.dart
                ├── campo_busqueda_barrio.dart
                └── estado_pantalla.dart       # cargando / error / vacío / sin conexión

test/
├── core/normalizar_texto_test.dart
├── features/barrios/
│   ├── domain/        # fiabilidad, buscador, estados
│   ├── data/          # mapper, repositorio (fake_cloud_firestore), preferencia (mock)
│   ├── application/   # controladores con overrides
│   └── presentation/  # widgets: estados, Semantics, textScaler 2.0
└── fixtures/barrios_fixture.dart   # datos de prueba marcados como de ejemplo

integration_test/
└── seleccion_barrio_flow_test.dart # flujo completo en emulador o dispositivo

firebase/
├── package.json                    # scripts de prueba de reglas
├── seed/                           # datos semilla SOLO para el emulador
└── test/firestore.rules.test.js

android/  ios/                      # generados por `flutter create`
```

**Structure Decision**: Un único proyecto Flutter en la raíz del repositorio, organizado por funcionalidad (`features/barrios`) con cuatro capas: `domain` (tipos y reglas puras), `data` (Firestore y almacenamiento local), `application` (controladores Riverpod) y `presentation` (pantallas y widgets). La navegación inicia directamente en `SeleccionBarrioScreen` (`/seleccion-barrio`) cuando el estado es `SinSeleccion`, mostrando un aviso informativo de que las funciones dependientes del barrio permanecen deshabilitadas hasta elegir uno; además `BarrioActivoScreen` (`/`) actúa como guardia de ruta mostrando el estado deshabilitado con acción `"Elegir barrio"` si se accede sin preferencia (`FR-002a`). La configuración de Firebase (`firebase.json`, `firestore.rules`) y las pruebas de reglas (`firebase/`) están en la raíz. No hay un backend propio: Cloud Firestore es el único servicio remoto. Las specs 002–005 agregarán nuevas carpetas dentro de `lib/features/` y reutilizarán `core/` y `barrios/domain`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No hay violaciones de la constitución. Esta sección no aplica.
