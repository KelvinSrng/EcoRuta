# Implementation Plan: Guía oficial de clasificación de residuos por tipo de funda

**Branch**: `003-guia-clasificacion-residuos` | **Date**: 2026-12-03 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/003-guia-clasificacion-residuos/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command. See `.specify/templates/plan-template.md` for the execution workflow.

## Summary

Esta especificación construye sobre `001-seleccion-barrio-y-base-datos` y `002-horarios-y-funda-por-barrio` la guía oficial del Municipio de Loja para separar residuos correctamente: permite consultar qué **sí va** y qué **no va** por tipo de funda (incluyendo una sección propia de **Manejo especial**), abrir la guía contextualmente desde cualquier funda mostrada en los horarios de `002` o de forma general desde `"Elige tu barrio"` y `"Tu barrio en Loja"`, y buscar residuos cotidianos de manera tolerante incluso sin conexión.

Enfoque técnico:
- Dos colecciones públicas de solo lectura en **Cloud Firestore**: `/guia_fundas/{fundaId}` y `/residuos_clasificados/{residuoId}` (`allow get, list: if true; allow write: if false;` en `firestore.rules`), consultadas en paralelo (`Source.server` con límite de 10 s → respaldo `Source.cache`) para disponer de toda la guía y el buscador offline sin dependencias externas.
- Lógica pura de fiabilidad (`evaluarFiabilidadCategoria`, `evaluarFiabilidadResiduo`) con umbral de **90 días** (aclaración Q5), ocultando cualquier asignación de funda o instrucción categórica cuando `estadoConfirmacion == no_confirmado` o `disposicion == sin_confirmacion` (aclaración Q2 y Principio V constitucional), y mostrando una categoría propia de `"Manejo especial (no en fundas domiciliarias)"` cuando existan ítems publicados (aclaración Q4).
- Buscador tolerante (`BuscadorResiduos`) reutilizando `normalizarTexto` de `001` y pantalla dedicada `/guia-residuos` (`GuiaResiduosScreen`) en un único desplazamiento vertical con buscador arriba y tarjetas expandibles (aclaraciones Q1 y Q3), reutilizando `BadgeFunda`, `VisualFunda`, `IndicadorEstadoDato` y `EstadoPantalla`.

El análisis técnico detallado está en [research.md](./research.md).

## Technical Context

**Language/Version**: Dart ≥ 3.5 (*sound null safety*, `strict-casts/inference/raw-types`) con Flutter estable ≥ 3.24 (validado sobre Flutter 3.35.7 / Dart 3.9.2)

**Primary Dependencies**: Reutiliza exactamente las dependencias ya instaladas en `pubspec.yaml` (`firebase_core`, `cloud_firestore`, `shared_preferences`, `flutter_riverpod`, `intl`, `flutter_localizations`, `flutter_lints`, `fake_cloud_firestore`, `integration_test`, `@firebase/rules-unit-testing`). Cero paquetes nuevos (YAGNI).

**Storage**: Cloud Firestore (colecciones `/guia_fundas` y `/residuos_clasificados`, solo lectura en cliente, persistencia offline activada); sin nueva persistencia local propia.

**Testing**: `flutter test` (unitarias de mapper, fiabilidad 90 días, buscador tolerante, controlador Riverpod y widgets con `textScaler: 2.0`, viewport `320×640` y `Semantics`), `integration_test` y Firebase Local Emulator Suite (`firestore.rules.test.js`).

**Target Platform**: Android 7.0+ (API 24) e iOS 13+ (Flutter Web solo para previsualización visual).

**Project Type**: App móvil Flutter + backend gestionado Cloud Firestore (módulo `lib/features/guia_residuos/` sobre la arquitectura modular existente).

**Performance Goals**: Carga de la guía oficial en ≤ 3 s con conexión móvil normal; filtrado instantáneo local en < 5 ms al escribir en el buscador; desplazamiento a 60 fps.

**Constraints**: Timeout máximo de 10 s hacia caché offline; prohibido emitir instrucciones categóricas o mostrar fundas asignadas en registros `no_confirmado`; umbral de vigencia de 90 días; cero cuentas, GPS ni servicios Firebase adicionales; áreas táctiles ≥ 48×48 dp; legible a escala 2.0.

**Scale/Scope**: ~3–8 categorías de fundas/manejo especial en `/guia_fundas` y ~30–200 ítems cotidianos en `/residuos_clasificados`; 1 pantalla dedicada `/guia-residuos` con puntos de entrada en `"Elige tu barrio"`, `"Tu barrio en Loja"` y fundas interactivas de `002`.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| # | Compuerta (Constitución v2.1.0) | Cómo la cumple este plan | Pre-diseño | Post-diseño |
|---|---------------------------------|---------------------------|------------|-------------|
| I | Móvil primero, accesibilidad, español local | Pantalla dedicada en columna única (`SafeArea`), `Wrap` compatible con `320×640` y escala `2.0`, áreas táctiles ≥ 48×48 dp, `Semantics` anunciando estado expandido/fundas/manejo especial y soporte de `BadgeFunda` (icono + texto + color) ([ui-guia-residuos.md](./contracts/ui-guia-residuos.md)) | ✅ | ✅ |
| II | Verificabilidad y trazabilidad | Toda categoría y residuo muestra `fuente` y `actualizadoEl`; `OrigenDato` proviene de `metadata.isFromCache`; registros vencidos (> 90 días) muestran `"Información vencida: puede haber cambiado"` conservando fecha original ([data-model.md](./data-model.md)) | ✅ | ✅ |
| III | Aislamiento de simulaciones | Cero datos simulados o de ejemplo en la guía real (`FR-010`); datos semilla aislados en `firebase/seed/` solo bajo `FIRESTORE_EMULATOR_HOST` | ✅ | ✅ |
| IV | Privacidad y permisos | Cero cuentas, cero GPS y cero almacenamiento de consultas de búsqueda en Firestore ni historial personal | ✅ | ✅ |
| V | Guía de residuos responsable | Datos oficiales de solo lectura; en `no_confirmado` / `sin_confirmacion` oculta funda asignada y listas `"Sí va"` / `"No va"` (aclaración Q2); manejo especial destacado con advertencia propia (Q4); cero extrapolación entre fundas | ✅ | ✅ |
| VI | Experiencia predecible y resiliente | Cubre carga, caché sin conexión, sin conexión sin datos, timeout 10 s, búsqueda sin resultados, catálogo vacío, vencido, no confirmado e incompleto con acciones útiles (`Reintentar`, `Limpiar búsqueda`) | ✅ | ✅ |
| VII | Simplicidad y arquitectura tipada | Reutiliza `normalizarTexto`, `Fiabilidad`, `OrigenDato`, `IndicadorEstadoDato`, `EstadoPantalla`, `VisualFunda`, `BadgeFunda` y paquetes ya presentes en `pubspec.yaml` | ✅ | ✅ |
| Stack | Flutter + Dart estricto, Firestore, `firestore.rules` | `allow get, list: if true; allow write: if false;` en `/guia_fundas` y `/residuos_clasificados`; sin secretos ni claves administrativas | ✅ | ✅ |
| Workflow | Compuertas de calidad | `flutter analyze`, `dart format --output=none --set-exit-if-changed .`, `flutter test`, `firestore.rules.test.js` y escenarios 1–9 en emulador ([quickstart.md](./quickstart.md)) | ✅ | ✅ |
| Alcance MVP | Spec 003 del mapa de 5 specs | Excluye recordatorios (`004`), estado/simulación de recorrido (`005`), cámara/IA y cuentas | ✅ | ✅ |

**Resultado**: ✅ Todas las compuertas pasan pre-diseño y post-diseño sin violaciones.

## Project Structure

### Documentation (this feature)

```text
specs/003-guia-clasificacion-residuos/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── firestore-guia-residuos.md
│   └── ui-guia-residuos.md
├── checklists/
│   └── requirements.md
└── tasks.md             # Generado por /speckit-tasks
```

### Source Code (repository root)

```text
firestore.rules                                  # Añade reglas de solo lectura para /guia_fundas y /residuos_clasificados

lib/
├── app.dart                                     # Añade ruta '/guia-residuos' con FiltroGuiaInicial opcional
├── core/
│   └── textos/textos_es.dart                    # Añade textos de guía, buscador, manejo especial y estados 003
└── features/
    ├── barrios/presentation/
    │   ├── seleccion_barrio_screen.dart         # Añade botón accesible para abrir guía sin exigir barrio
    │   └── barrio_activo_screen.dart            # Añade acceso general a guía en vista activa
    ├── horarios/presentation/widgets/
    │   ├── badge_funda.dart                     # Soporta onTap opcional accesible para abrir guía contextual
    │   ├── tarjeta_proxima_recoleccion.dart     # Enlaza funda hacia /guia-residuos con FiltroGuiaInicial
    │   ├── lista_turnos_semanales.dart          # Enlaza fundas semanales hacia /guia-residuos
    │   └── seccion_horarios_barrio.dart         # Propaga callback de apertura contextual
    └── guia_residuos/
        ├── domain/
        │   ├── guia_funda.dart                  # GuiaFunda, CategoriaGuiaConsultada
        │   ├── residuo_clasificado.dart         # DisposicionResiduo, ResiduoClasificado, ResiduoConsultado
        │   ├── filtro_guia_inicial.dart         # FiltroGuiaInicial y emparejamiento puro sin extrapolación
        │   ├── fiabilidad_guia.dart             # evaluarFiabilidadCategoria y evaluarFiabilidadResiduo (90 días, Q2)
        │   ├── buscador_residuos.dart           # BuscadorResiduos tolerante usando normalizarTexto
        │   ├── guia_consultada.dart             # GuiaConsultada, CategoriaEspecialConsultada
        │   ├── estado_guia_residuos.dart        # Clase sellada EstadoGuiaResiduos
        │   └── guia_residuos_repository.dart    # Interfaz GuiaResiduosRepository
        ├── data/
        │   ├── guia_firestore_mapper.dart       # Mapeo estricto de /guia_fundas y /residuos_clasificados
        │   └── catalogo_guia_firestore.dart     # Fetch paralelo server (timeout 10 s) -> respaldo cache
        ├── application/
        │   ├── providers.dart                   # Provider de GuiaResiduosRepository
        │   └── guia_residuos_controller.dart    # GuiaResiduosController, busquedaResiduoProvider, residuosFiltradosProvider
        └── presentation/
            ├── guia_residuos_screen.dart        # Pantalla dedicada /guia-residuos con buscador y categorías expandibles
            └── widgets/
                ├── campo_busqueda_residuo.dart  # Buscador accesible con limpiar búsqueda
                ├── tarjeta_guia_funda.dart      # Tarjeta expandible de funda (ocultando listas si noConfirmado)
                ├── tarjeta_manejo_especial.dart # Tarjeta propia de manejo especial (Q4)
                └── tarjeta_residuo.dart         # Tarjeta de resultado de búsqueda (oculta funda si noConfirmado)

test/
├── fixtures/guia_residuos_fixture.dart
└── features/guia_residuos/
    ├── domain/
    │   ├── fiabilidad_guia_test.dart
    │   └── buscador_residuos_test.dart
    ├── data/
    │   ├── guia_firestore_mapper_test.dart
    │   └── catalogo_guia_firestore_test.dart
    ├── application/
    │   └── guia_residuos_controller_test.dart
    └── presentation/
        ├── guia_residuos_screen_test.dart
        └── accesibilidad_guia_test.dart

integration_test/
└── guia_residuos_flow_test.dart

firebase/
├── seed/
│   ├── guia_fundas.seed.json                    # Categorías de ejemplo solo para emulador
│   ├── residuos_clasificados.seed.json          # Residuos de ejemplo solo para emulador
│   └── cargar_semilla.js                        # Actualizado para sembrar barrios + horarios + guía
└── test/firestore.rules.test.js                 # Ampliado para /guia_fundas y /residuos_clasificados
```

**Structure Decision**: Mismo patrón modular por funcionalidad usado en `lib/features/barrios/` y `lib/features/horarios/`, añadiendo `lib/features/guia_residuos/` con separación estricta entre dominio puro, mapeo/repositorio Cloud Firestore, controladores Riverpod y presentación accesible.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

*Sin desviaciones ni violaciones constitucionales que justificar.*
