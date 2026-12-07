# Implementation Plan: Estado del recorrido del camión recolector y modo de simulación

**Branch**: `005-estado-recorrido-y-simulacion` | **Date**: 2026-12-03 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/005-estado-recorrido-y-simulacion/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command. See `.specify/templates/plan-template.md` for the execution workflow.

## Summary

Esta funcionalidad completa la quinta y última especificación del MVP de EcoRuta Loja (`005-estado-recorrido-y-simulacion`), permitiendo a la ciudadanía consultar el estado oficial publicado del recorrido del camión recolector para su barrio activo (`001`) y turnos/fundas (`002`), junto con un modo explícito de simulación demostrativa paso a paso bajo aislamiento estricto.

Enfoque técnico:
- **Consulta real puntual de solo lectura**: Colección `/estados_recorrido/{barrioId}` en **Cloud Firestore** (`allow get: if true; allow list, write: if false;` en `firestore.rules`), consultada por `barrioId` (`Source.server` con límite de 10 s → respaldo `Source.cache`). Si no existe publicación o el reporte declara ausencia de seguimiento activo, muestra `"Sin seguimiento en tiempo real publicado"` sin inventar posiciones.
- **Separación estricta en tiempo de compilación**: Dos jerarquías de dominio disjuntas en Dart (`EstadoRecorridoOficial` / `PublicacionRecorridoVerificada` / `EstimacionPasoCamion` / `EstadoConsultaRecorrido` frente a `EstadoSimulacionRecorrido` / `EtapaSimulacionRecorrido` / `FuenteSimulacionDemo`), impidiendo estructuralmente mezclar o convertir datos de demo en datos oficiales o escribir desde la simulación en Firestore o en las preferencias locales de `001`–`004`.
- **Vigencia operativa en hora de Loja (ECT, UTC-5)**: Reglas puras `evaluarFiabilidadRecorrido` con 4 campos obligatorios mínimos (`barrioId`, `estadoOperativo`, `fuente`, `actualizadoEl` no futuro `≤ 15 min`), campos opcionales (`tramoActual`, `nombreFunda`, `estimacionPaso`) y umbral único de vencimiento de **2 horas** (o `validoHasta` si es anterior), reutilizando `OrigenDato`, `Fiabilidad`, `IndicadorEstadoDato` y `BadgeFunda`.
- **Simulación paso a paso determinista**: Pantalla `/estado-recorrido` con selector explícito `"Estado real"` (por defecto) y `"Simulación (Demo)"`, etiqueta persistente `"Simulación · Demo · Dato de ejemplo"` (`icono + texto + color`), 5 etapas genéricas en memoria independientes del barrio real con avance cada 3 s (`Iniciar`, `Pausar`, `Reanudar`, `Reiniciar`, `Paso anterior`, `Siguiente paso`) y limpieza garantizada de `Timer`.

El análisis detallado de decisiones está en [research.md](./research.md).

## Technical Context

**Language/Version**: Dart `>= 3.5.0 < 4.0.0` (*sound null safety*, `strict-casts: true`, `strict-inference: true`, `strict-raw-types: true`) con Flutter estable (`uses-material-design: true`)

**Primary Dependencies**: Reutiliza exclusivamente las dependencias ya declaradas en `pubspec.yaml` (`firebase_core`, `cloud_firestore`, `flutter_riverpod`, `intl`, `flutter_localizations`; y dev dependencies `flutter_lints`, `fake_cloud_firestore`, `mocktail`, `integration_test`, `@firebase/rules-unit-testing`). **Cero paquetes nuevos (YAGNI).**

**Storage**: Cloud Firestore (nueva colección `/estados_recorrido/{barrioId}`, solo `get` público en cliente, persistencia offline activada); simulación 100 % en memoria (`FuenteSimulacionDemo`), sin escrituras en Firestore ni en `shared_preferences`.

**Testing**: `flutter test` (unitarias de dominio/fiabilidad 2 h/mapper/repositorio/controladores real y simulación, pruebas de *widgets* para los 10 estados reales, etiqueta persistente demo, controles paso a paso y accesibilidad en `320×640` con `textScaler: 2.0` y `Semantics`), `integration_test` y Firebase Local Emulator Suite (`firebase/test/firestore.rules.test.js`).

**Target Platform**: Android 7.0+ (API 24) e iOS 13+ (compilación Web solo para previsualización visual de maquetación).

**Project Type**: App móvil Flutter + backend gestionado Cloud Firestore (extensión modular `lib/features/recorrido/` sobre el proyecto existente).

**Performance Goals**: Respuesta real visible en ≤ 3 s con conexión móvil normal; cambio de modo y controles de simulación en < 16 ms (60 fps); avance paso a paso determinista cada 3 s sin fugas de temporizadores.

**Constraints**: Timeout máximo de 10 s hacia respaldo en caché; umbral de vigencia de 2 horas en ECT (`UTC-5`); cero cuentas, cero inicio de sesión, cero permiso o recolección de GPS, cero Firebase Auth/Cloud Functions; áreas táctiles `>= 48×48 dp`; legible en `320×640` con `textScaler: 2.0`.

**Scale/Scope**: 1 documento opcional por barrio en `/estados_recorrido/{barrioId}`; 1 ruta nueva (`/estado-recorrido`), tarjeta resumen compacta en `BarrioActivoScreen`, acceso secundario desde `SeleccionBarrioScreen`, 5 etapas fijas en `FuenteSimulacionDemo`.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| # | Compuerta (Constitución v2.1.0) | Cómo la cumple este plan | Pre-diseño | Post-diseño |
|---|---------------------------------|---------------------------|------------|-------------|
| I | Móvil primero, accesibilidad, español local | Pantalla vertical en `SafeArea`, controles `>= 48×48 dp`, `Wrap`/columna adaptable probada a `320×640` con `textScaler: 2.0`, `Semantics` + `liveRegion` en `IndicadorEstadoDato` y resumen de etapa, icono + texto + color en todos los estados ([ui-estado-recorrido.md](./contracts/ui-estado-recorrido.md)) | ✅ | ✅ |
| II | Verificabilidad y trazabilidad | Tipos separados para dato oficial (`EstadoRecorridoOficial` + `PublicacionRecorridoVerificada`), caché (`OrigenDato.cache`), estimación (`EstimacionPasoCamion`) y simulación; `fuente` y `actualizadoEl` obligatorios en ECT; umbral 2 h ([data-model.md](./data-model.md)) | ✅ | ✅ |
| III | Aislamiento de simulaciones | Etiqueta persistente `"Simulación · Demo · Dato de ejemplo"` (icono + texto + color); `SimulacionRecorridoController` no importa Firestore, `001`, `002`, `003` ni `004`; escenario genérico de 5 etapas en memoria reiniciable en cualquier momento ([simulacion-y-aislamiento.md](./contracts/simulacion-y-aislamiento.md)) | ✅ | ✅ |
| IV | Privacidad y permisos | Cero cuentas, cero inicio de sesión, cero solicitudes de permiso GPS ni ubicación en segundo plano; reglas públicas sin datos personales | ✅ | ✅ |
| V | Guía contextualizada por barrio | Lectura puntual por `barrioId` elegido manualmente en `001`; al cambiar de barrio se descarta el estado anterior mediante ticket `_solicitudActiva`; barrios sin publicación muestran `"Sin seguimiento en tiempo real publicado"` sin extrapolar vecinos | ✅ | ✅ |
| VI | Experiencia predecible y resiliente | Cubre explícitamente los 10 estados de `FR-006` con acciones útiles y controles reversibles (`Iniciar`, `Pausar`, `Reanudar`, `Reiniciar`, pasos manuales) | ✅ | ✅ |
| VII | Simplicidad y arquitectura tipada | Cero paquetes nuevos y cero servicios Firebase adicionales (sin Auth, Functions, RTDB, Analytics ni Crashlytics); reutiliza `OrigenDato`, `Fiabilidad`, `Reloj`, `IndicadorEstadoDato` y `BadgeFunda`; capas `domain`/`data`/`application`/`presentation` en `lib/features/recorrido/` | ✅ | ✅ |
| Stack | Flutter + Dart estricto, Firestore, `firestore.rules`, sin secretos | `analysis_options.yaml` estricto sin `dynamic` en dominio; `allow get: if true; allow list, write: if false;` en `/estados_recorrido/{barrioId}`; semilla de emulador en `firebase/seed/` ([firestore-estados-recorrido.md](./contracts/firestore-estados-recorrido.md)) | ✅ | ✅ |
| Workflow | Compuertas de calidad | `flutter analyze`, `dart format --output=none --set-exit-if-changed .`, `flutter test`, `npm test` en `firebase/` y verificación en emulador ([quickstart.md](./quickstart.md)) | ✅ | ✅ |
| Alcance MVP | Spec 005 del mapa de 5 specs | Completa el MVP (`001`–`005`) sin modificar el contrato funcional ni los datos de `001`–`004` | ✅ | ✅ |

**Resultado**: ✅ Todas las compuertas constitucionales pasan tanto antes como después del diseño de Phase 1 sin excepciones ni violaciones.

## Project Structure

### Documentation (this feature)

```text
specs/005-estado-recorrido-y-simulacion/
├── spec.md                                     # Especificación funcional y aclaraciones Q1–Q5
├── plan.md                                     # Este archivo (/speckit-plan)
├── research.md                                 # Decisiones técnicas y análisis de alternativas
├── data-model.md                               # Jerarquías tipadas disjuntas (oficial vs. demo)
├── quickstart.md                               # Guía de validación automatizada y en emulador
├── checklists/
│   └── requirements.md                         # Checklist de calidad de especificación (16/16)
├── contracts/
│   ├── firestore-estados-recorrido.md          # Esquema /estados_recorrido/{barrioId} y firestore.rules
│   ├── simulacion-y-aislamiento.md             # Frontera en compilación y máquina de estados demo
│   └── ui-estado-recorrido.md                  # Navegación, 10 estados reales y accesibilidad móvil
└── tasks.md                                    # Generado por /speckit-tasks (no creado aquí)
```

### Source Code (repository root)

```text
firestore.rules                                 # Añade match /estados_recorrido/{barrioId} (solo get público)

firebase/
├── seed/
│   ├── estados_recorrido.seed.json             # Semilla local para emulador (vigente, vencido, no_confirmado, incompleto)
│   └── cargar_semilla.js                       # Carga opcional de estados_recorrido en emulador
└── test/
    └── firestore.rules.test.js                 # Amplía cobertura: get permitido, list y write denegados en /estados_recorrido

lib/
├── app.dart                                    # Añade ruta '/estado-recorrido' hacia EstadoRecorridoScreen
├── core/
│   ├── fecha/formato_fecha.dart                # Añade formatearFechaHoraLojaEs (ECT UTC-5 con hora HH:mm)
│   └── textos/textos_es.dart                   # Textos de los 10 estados reales y controles/etiquetas de Simulación/Demo
└── features/
    ├── barrios/presentation/
    │   ├── barrio_activo_screen.dart           # Integra TarjetaResumenEstadoRecorrido (solo estado real)
    │   └── seleccion_barrio_screen.dart        # Añade acceso secundario a /estado-recorrido cuando no hay barrio activo
    └── recorrido/
        ├── domain/
        │   ├── estado_recorrido_oficial.dart   # EstadoOperativoRecorrido, EstimacionPasoCamion, EstadoRecorridoOficial
        │   ├── fiabilidad_recorrido.dart       # evaluarFiabilidadRecorrido (2 h vigencia, 15 min tolerancia futura, 4 obligatorios)
        │   ├── consulta_estado_recorrido.dart  # PublicacionRecorridoVerificada y sealed EstadoConsultaRecorrido
        │   ├── recorrido_oficial_repository.dart # Interfaz RecorridoOficialRepository (solo lectura real)
        │   └── simulacion_recorrido.dart       # EstadoReproduccionSimulacion, EtapaSimulacionRecorrido, EstadoSimulacionRecorrido (aislado)
        ├── data/
        │   ├── recorrido_firestore_mapper.dart # Mapeo tipado seguro desde Firestore sin dynamic inseguro
        │   ├── recorrido_oficial_firestore.dart # Lectura Source.server (10 s) -> respaldo Source.cache
        │   └── fuente_simulacion_demo.dart     # FuenteSimulacionDemo con 5 etapas genéricas en memoria
        ├── application/
        │   ├── providers.dart                  # Providers de repositorio oficial, fuente demo y controladores aislados
        │   ├── recorrido_oficial_controller.dart # Consulta reactiva al barrio activo (001) + apoyo opcional de horarios (002)
        │   └── simulacion_recorrido_controller.dart # Máquina de estados determinista (3 s/etapa, iniciar/pausar/reanudar/reiniciar/pasos)
        └── presentation/
            ├── estado_recorrido_screen.dart    # Pantalla /estado-recorrido con selector ("Estado real" vs "Simulación (Demo)")
            └── widgets/
                ├── tarjeta_resumen_estado_recorrido.dart # Tarjeta compacta en BarrioActivoScreen (solo estado real)
                ├── vista_estado_real_recorrido.dart # Renderizado accesible de los 10 estados oficiales y trazabilidad
                └── vista_simulacion_demo.dart  # Banner persistente "Simulación · Demo · Dato de ejemplo", pasos y controles

test/
├── fixtures/recorrido_fixture.dart             # Fixtures deterministas de estados oficiales (sin mezclar con demo)
└── features/recorrido/
    ├── domain/
    │   ├── fiabilidad_recorrido_test.dart
    │   └── simulacion_recorrido_test.dart
    ├── data/
    │   ├── recorrido_firestore_mapper_test.dart
    │   └── recorrido_oficial_firestore_test.dart
    ├── application/
    │   ├── recorrido_oficial_controller_test.dart
    │   └── simulacion_recorrido_controller_test.dart
    └── presentation/
        ├── estado_recorrido_screen_test.dart
        ├── tarjeta_resumen_estado_recorrido_test.dart
        └── accesibilidad_recorrido_test.dart

integration_test/
└── estado_recorrido_flow_test.dart             # Flujo E2E: estado real, ausencia de seguimiento, cambio de barrio y aislamiento demo
```

**Structure Decision**: Mismo patrón modular por funcionalidad que `lib/features/barrios/`, `lib/features/horarios/`, `lib/features/guia_residuos/` y `lib/features/recordatorios/`, creando `lib/features/recorrido/` con separación física y tipada en tiempo de compilación entre la rama oficial (`estado_recorrido_oficial.dart`, `consulta_estado_recorrido.dart`, `recorrido_oficial_firestore.dart`, `recorrido_oficial_controller.dart`) y la rama de simulación (`simulacion_recorrido.dart`, `fuente_simulacion_demo.dart`, `simulacion_recorrido_controller.dart`).

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

*No hay violaciones de la constitución ni excepciones que justificar. Se reutilizan el stack oficial (Flutter/Dart + Cloud Firestore) y todas las dependencias existentes en `pubspec.yaml`, sin agregar servicios ni paquetes externos.*
