# Implementation Plan: Consulta de horarios y tipo de funda por barrio

**Branch**: `002-horarios-y-funda-por-barrio` | **Date**: 2026-11-26 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/002-horarios-y-funda-por-barrio/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command. See `.specify/templates/plan-template.md` for the execution workflow.

## Summary

Esta especificación construye sobre `001-seleccion-barrio-y-base-datos` el núcleo de consulta ciudadana de EcoRuta Loja: mostrar directamente en la pantalla principal del barrio activo (`BarrioActivoScreen`) la próxima recolección, la funda correspondiente y el calendario semanal completo del barrio elegido.

Enfoque técnico:
- Colección `/horarios_barrio/{barrioId}` en **Cloud Firestore** consultada por `barrioId` (`Source.server` con límite de 10 s → respaldo `Source.cache`), sin `list` público ni escrituras desde cliente en `firestore.rules`.
- Cálculo puro de `ProximaRecoleccion` en hora oficial de Loja (**ECT = UTC-5**), avanzando al siguiente turno cuando la ventana estimada de hoy ya terminó (aclaración Q2).
- Reglas puras `evaluarFiabilidadHorario` (umbral **30 días**, turnos parciales visibles marcando campos ausentes, aclaraciones Q3 y Q5) reutilizando `Fiabilidad`, `OrigenDato` e `IndicadorEstadoDato` de `001`.
- Identificación visual de fundas (`BadgeFunda`) combinando icono + nombre oficial + color de contraste ≥ 4.5:1 (aclaración Q4).

El análisis técnico detallado está en [research.md](./research.md).

## Technical Context

**Language/Version**: Dart ≥ 3.5 (*sound null safety*, `strict-casts/inference/raw-types`) con Flutter estable ≥ 3.24 (validado sobre Flutter 3.35.7 / Dart 3.9.2)

**Primary Dependencies**: Reutiliza exactamente las dependencias ya instaladas en `pubspec.yaml` (`firebase_core`, `cloud_firestore`, `shared_preferences`, `flutter_riverpod`, `intl`, `flutter_localizations`, `flutter_lints`, `fake_cloud_firestore`, `integration_test`, `@firebase/rules-unit-testing`). Cero paquetes nuevos (YAGNI).

**Storage**: Cloud Firestore (colección `/horarios_barrio/{barrioId}`, solo `get` en cliente, persistencia offline activada); sin nueva persistencia local propia (usa el `barrioId` guardado por `001`).

**Testing**: `flutter test` (unitarias de dominio/cálculo ECT/fiabilidad/mapper/repositorio y pruebas de widgets con `textScaler` 2.0 y `Semantics`), `integration_test` y Firebase Local Emulator Suite (`firestore.rules.test.js`).

**Target Platform**: Android 7.0+ (API 24) e iOS 13+ (Flutter Web solo para previsualización visual).

**Project Type**: App móvil Flutter + backend gestionado Cloud Firestore (extensión modular sobre el proyecto raíz existente).

**Performance Goals**: Carga de calendario del barrio activo en ≤ 3 s con conexión normal; cálculo de próxima recolección y orden semanal en < 5 ms; desplazamiento a 60 fps.

**Constraints**: Timeout máximo de 10 s hacia respaldo en caché; cero extrapolación entre barrios; zona horaria fija ECT (`UTC-5`); cero cuentas, GPS ni servicios Firebase extra; áreas táctiles ≥ 48×48 dp; legible a escala 2.0.

**Scale/Scope**: 1 documento por barrio en `/horarios_barrio/{barrioId}` (tipicamente 1–14 turnos semanales por barrio); integración directa en `BarrioActivoScreen` sin pantallas o rutas nuevas.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| # | Compuerta (Constitución v2.1.0) | Cómo la cumple este plan | Pre-diseño | Post-diseño |
|---|---------------------------------|---------------------------|------------|-------------|
| I | Móvil primero, accesibilidad, español local | Integración directa en `BarrioActivoScreen` en una columna (`SafeArea`), ≥48 dp, `Semantics` + `liveRegion`, nombre + icono + color en fundas, escala 2.0 ([ui-horarios.md](./contracts/ui-horarios.md)) | ✅ | ✅ |
| II | Verificabilidad y trazabilidad | Ventanas horarias siempre etiquetadas como estimación con nota referencial; `fuente` y `actualizadoEl` obligatorios; `OrigenDato` desde `isFromCache` del SDK; nunca fecha del teléfono ([data-model.md](./data-model.md)) | ✅ | ✅ |
| III | Aislamiento de simulaciones | Cero horarios simulados en app (FR-011); semilla exclusiva para emulador en `firebase/seed/` | ✅ | ✅ |
| IV | Privacidad y permisos | Solo usa `barrioId` local de `001`; cero cuenta, cero GPS, cero historial en Firestore | ✅ | ✅ |
| V | Guía contextualizada por barrio | Lectura puntual por `barrioId` (`doc(barrioId).get()`); al cambiar barrio se limpia el estado anterior; barrios sin doc muestran `HorarioSinPublicar` sin extrapolar vecinos (FR-010) | ✅ | ✅ |
| VI | Experiencia predecible y resiliente | Cubre los 6 estados de `FR-012` con acciones `"Reintentar"` / `"Cambiar barrio"` y turnos parciales marcados explícitamente | ✅ | ✅ |
| VII | Simplicidad y arquitectura tipada | Reutiliza `OrigenDato`, `Fiabilidad`, `Reloj`, `IndicadorEstadoDato` y dependencias existentes (cero paquetes nuevos, cero servicios Firebase extra); módulo propio `lib/features/horarios/` | ✅ | ✅ |
| Stack | Flutter + Dart estricto, Firestore, `firestore.rules` | `allow get: if true; allow list, write: if false;` en `/horarios_barrio/{barrioId}`; cero secretos | ✅ | ✅ |
| Workflow | Compuertas de calidad | `flutter analyze`, `dart format`, `flutter test`, `firestore.rules.test.js` y validación en dispositivo ([quickstart.md](./quickstart.md)) | ✅ | ✅ |
| Alcance MVP | Spec 002 del mapa de 5 specs | Excluye guía detallada de residuos (`003`), recordatorios (`004`) y recorrido/simulación (`005`) | ✅ | ✅ |

**Resultado**: ✅ Todas las compuertas pasan sin excepciones ni violaciones.

## Project Structure

### Documentation (this feature)

```text
specs/002-horarios-y-funda-por-barrio/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── firestore-horarios.md
│   └── ui-horarios.md
├── checklists/
│   └── requirements.md
└── tasks.md             # Generado por /speckit-tasks
```

### Source Code (repository root)

```text
firestore.rules                                  # Añade regla de solo get para /horarios_barrio/{barrioId}

lib/
├── core/
│   ├── fecha/formato_fecha.dart                 # Reutilizado (+ nombre de día semanal y hora ECT)
│   └── textos/textos_es.dart                    # Textos de horarios, estimaciones, fundas y estados
└── features/
    ├── barrios/
    │   └── presentation/
    │       └── barrio_activo_screen.dart        # Integra SeccionHorariosBarrio cuando estado es BarrioActivo
    └── horarios/
        ├── domain/
        │   ├── hora_minuto.dart                 # HoraMinuto inmutable (HH:mm)
        │   ├── turno_recoleccion.dart           # TurnoRecoleccion (día, horas opcionales, funda, nota)
        │   ├── horario_barrio.dart              # HorarioBarrio (barrioId, turnos, confirmación, fuente, fecha, activo)
        │   ├── fiabilidad_horario.dart          # evaluarFiabilidadHorario(horario, ahoraUtc) con umbral 30 días
        │   ├── proxima_recoleccion.dart         # TurnoConEstado, ProximaRecoleccion y cálculo ECT (UTC-5)
        │   ├── horario_consultado.dart          # HorarioConsultado (horario + origen + fiabilidad + próxima + turnos)
        │   ├── estado_horario_barrio.dart       # Clase sellada EstadoHorarioBarrio
        │   └── horario_barrios_repository.dart  # Interfaz HorarioBarriosRepository
        ├── data/
        │   ├── horario_firestore_mapper.dart    # Mapeo estricto de documento y turnos[]
        │   └── horario_barrios_firestore.dart   # Server doc(barrioId).get() -> timeout 10 s -> cache
        ├── application/
        │   ├── providers.dart                   # Provider de HorarioBarriosRepository
        │   └── horario_barrio_controller.dart   # Observa barrioActivoControllerProvider y recarga por barrioId
        └── presentation/
            └── widgets/
                ├── visual_funda.dart            # Mapeo puro claveColor -> icono + paleta accesible
                ├── badge_funda.dart             # Widget icono + nombre oficial + color + Semantics
                ├── tarjeta_proxima_recoleccion.dart
                ├── lista_turnos_semanales.dart
                └── seccion_horarios_barrio.dart # Orquesta estados, resumen, calendario y trazabilidad

test/
├── fixtures/horarios_fixture.dart
└── features/horarios/
    ├── domain/
    │   ├── fiabilidad_horario_test.dart
    │   └── proxima_recoleccion_test.dart
    ├── data/
    │   ├── horario_firestore_mapper_test.dart
    │   └── horario_barrios_firestore_test.dart
    ├── application/
    │   └── horario_barrio_controller_test.dart
    └── presentation/
        ├── badge_funda_test.dart
        ├── seccion_horarios_barrio_test.dart
        └── accesibilidad_horarios_test.dart

integration_test/
└── consulta_horarios_flow_test.dart

firebase/
├── seed/
│   ├── horarios.seed.json                       # Horarios de ejemplo solo para emulador
│   └── cargar_semilla.js                        # Actualizado para sembrar barrios + horarios_barrio
└── test/firestore.rules.test.js                 # Ampliado para /horarios_barrio/{barrioId}
```

**Structure Decision**: Extensión modular del proyecto Flutter único existente añadiendo `lib/features/horarios/` y reutilizando `core/`, `OrigenDato`, `Fiabilidad`, `IndicadorEstadoDato` y `EstadoPantalla` de `001`. La vista principal `BarrioActivoScreen` incrusta `SeccionHorariosBarrio` sin romper ninguna prueba existente de `001`.

## Complexity Tracking

No hay violaciones de la constitución. Esta sección no aplica.
