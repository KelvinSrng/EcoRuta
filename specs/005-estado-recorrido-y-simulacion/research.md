# Research: Estado del recorrido del camión recolector y modo de simulación

**Feature**: `005-estado-recorrido-y-simulacion` | **Date**: 2026-12-03 | **Plan**: [plan.md](./plan.md)

## Decisiones técnicas y análisis de alternativas

### 1. Fuente remota puntual en Cloud Firestore y reglas mínimas (`firestore.rules`)

- **Decisión**: Incorporar la colección pública de solo lectura `/estados_recorrido/{barrioId}` en Cloud Firestore, siguiendo exactamente el mismo patrón de mínimo privilegio de `/horarios_barrio/{barrioId}` (`allow get: if true; allow list, write: if false;`), sin índices compuestos en `firestore.indexes.json` y con estrategia de lectura `Source.server` (límite de 10 s) → respaldo `Source.cache`.
- **Justificación**:
  - Permite consultar exclusivamente el documento del barrio activo elegido por la persona en `001` sin exponer listados masivos ni permitir escrituras desde la aplicación ciudadana (`FR-015`, `SC-006`).
  - La respuesta `doc.metadata.isFromCache` del SDK oficial determina de forma objetiva si el estado proviene de caché offline o de consulta confirmada en servidor, reutilizando `OrigenDato` (`servidor` / `cache`) de `001` y `002`.
  - Cuando el documento no existe (`!exists`), está inactivo (`activo == false`) o declara explícitamente `estadoOperativo == 'sin_seguimiento_en_vivo'`, el repositorio retorna `RecorridoSinSeguimientoPublicado` sin generar error ni inventar posiciones (`FR-006.9`, `FR-007`).
- **Alternativas descartadas**:
  - Permitir `list` público en `/estados_recorrido`: innecesario porque la app siempre consulta por el único `barrioId` activo y ampliaría innecesariamente la superficie de lectura.
  - Usar Realtime Database o Cloud Functions para un estado por barrio: viola la regla de simplicidad y restricción de servicios Firebase (Constitución VII y exclusión explícita de `Cloud Functions`).
  - Leer únicamente en memoria sin colección remota: impediría probar de forma verificable los estados reales en vivo confirmado, caché offline, vencido, incompleto y pendiente de confirmación municipal.

### 2. Separación estricta en tiempo de compilación entre datos reales, caché, estimaciones y simulación

- **Decisión**: Estructurar los modelos de dominio en dos jerarquías completamente disjuntas sin supertipos compartidos ni funciones de conversión entre ellas:
  1. **Rama oficial / caché / estimación**:
     - `EstadoRecorridoOficial` (contiene `EstadoOperativoRecorrido`, `EstadoConfirmacion`, `fuente`, `actualizadoEl`, `validoHasta`, y un value object dedicado `EstimacionPasoCamion?` para cualquier ventana o hora aproximada de paso).
     - `PublicacionRecorridoVerificada` une de manera obligatoria `datos` + `OrigenDato` (`servidor` o `cache`) + `Fiabilidad` (`vigente`, `vencido`, `noConfirmado`, `incompleto`).
     - `EstadoConsultaRecorrido` (`sealed class`) modela exhaustivamente los estados reales de la UI.
  2. **Rama de simulación aislada**:
     - `EstadoSimulacionRecorrido`, `EtapaSimulacionRecorrido` y `EstadoReproduccionSimulacion` viven en archivos dedicados sin importar `cloud_firestore`, `barrios`, `horarios`, `guia_residuos` ni `recordatorios`.
     - `SimulacionRecorridoController` consume únicamente `FuenteSimulacionDemo` (datos en memoria) y un creador de temporizador inyectable (`TimerFactory`), sin recibir `FirebaseFirestore` ni repositorios o almacenes locales reales en su constructor.
- **Justificación**:
  - Garantiza por sistema de tipos de Dart (`strict-casts`, `strict-inference`, `strict-raw-types`) que ningún widget del modo real pueda recibir un `EstadoSimulacionRecorrido` y que el controlador de simulación no pueda escribir en Firestore ni alterar preferencias de `001`–`004` (`FR-005`, `FR-011`, Constitución II, III y VII).
- **Alternativas descartadas**:
  - Usar una sola clase `EstadoRecorrido` con una bandera booleana `bool esSimulacion`: propenso a errores de presentación si una pantalla olvida comprobar la bandera o reutiliza widgets reales con datos de ejemplo.

### 3. Reglas de fiabilidad, obligatoriedad mínima y vigencia de 2 horas en hora de Loja (UTC-5)

- **Decisión**: Implementar la función pura `evaluarFiabilidadRecorrido(EstadoRecorridoOficial registro, DateTime ahoraUtc)` con:
  - **Umbral de vigencia operativo**: `Duration(hours: 2)` desde `actualizadoEl`, o `validoHasta` si existe y es anterior (`ahoraUtc.isAfter(limite)` → `Fiabilidad.vencido`).
  - **Tolerancia frente a fecha futura inválida**: `Duration(minutes: 15)` (`actualizadoEl.isAfter(ahoraUtc.add(Duration(minutes: 15)))` → `Fiabilidad.incompleto`), ajustada a la escala horaria de un recorrido en vivo (más estricta que el margen de 1 día usado para catálogos mensuales/trimestrales en `001`/`002`).
  - **Campos obligatorios mínimos (aclaración Q3)**: `barrioId` no vacío, `estadoOperativo != null`, `fuente` no vacía y `actualizadoEl != null` dentro de la tolerancia futura. Si falta cualquiera de los cuatro → `Fiabilidad.incompleto`.
  - **Campos opcionales**: `tramoActual`, `nombreFunda`/`claveColorFunda` y `estimacionPaso` (si `horaEstimadaInicio` o `horaEstimadaFin` vienen inválidas o invertidas, el mapper descarta la estimación sin invalidar el registro). Si falta funda en el reporte oficial pero `002` tiene turno confirmado próximo/activo para ese barrio, la UI muestra la funda confirmada de `002` claramente contextualizada como referencia del calendario del barrio.
  - **Confirmación municipal**: `estadoConfirmacion != EstadoConfirmacion.confirmado` → `Fiabilidad.noConfirmado`.
  - **Precedencia con `sinSeguimientoEnVivo`**: Si `!exists` o `!activo` o `estadoOperativo == sinSeguimientoEnVivo` (cuando está confirmado y con metadatos completos o sin documento), retorna `RecorridoSinSeguimientoPublicado` (preservando metadatos si el documento los aporta); si un documento con `sinSeguimientoEnVivo` trae `incompleto` o `noConfirmado`, prevalece la honestidad de que no hay seguimiento en vivo confirmado.
  - **Formato de fecha y hora**: Reutilizar `aHoraLoja(...)` en `lib/core/fecha/formato_fecha.dart` agregando `formatearFechaHoraLojaEs(DateTime)` para mostrar fecha y hora exacta en `ECT (UTC-5)`, indispensable cuando la caducidad es de 2 horas.
- **Justificación**: Cumple exactamente las aclaraciones Q2 y Q3, evita falsos vencimientos por zona horaria del dispositivo (`Edge Cases`) y reutiliza `Fiabilidad` y `OrigenDato` de `001`–`003`.

### 4. Máquina de estados de la simulación de 5 etapas y control determinista de temporizador

- **Decisión**: Diseñar `SimulacionRecorridoController` (Notifier de Riverpod en memoria) respaldado por `FuenteSimulacionDemo` (constante en memoria con 5 etapas genéricas sobre `"Sector de ejemplo — Loja"`):
  1. *Paso 1/5*: Preparación del turno ilustrativo y verificación de funda de ejemplo (Verde — orgánicos, dato de ejemplo).
  2. *Paso 2/5*: Salida desde estación municipal de ejemplo hacia el sector ilustrativo.
  3. *Paso 3/5*: Recorrido activo por calles principales del sector de ejemplo.
  4. *Paso 4/5*: Cobertura de últimas manzanas del sector de ejemplo.
  5. *Paso 5/5*: Recorrido ilustrativo completado en el sector de ejemplo.
- **Comportamiento determinista de controles**:
  - `iniciar()`: desde `listo` o `completado`, sitúa en paso 1 (`indice = 0`), pasa a `enCurso` y arranca un único `Timer.periodic(Duration(seconds: 3))` tras cancelar cualquier temporizador previo.
  - `pausar()`: si está `enCurso`, cancela el temporizador y pasa a `pausado` manteniendo `indiceEtapaActual`.
  - `reanudar()`: si está `pausado`, pasa a `enCurso` y crea un nuevo `Timer.periodic(Duration(seconds: 3))` desde `indiceEtapaActual`.
  - `reiniciar()`: en cualquier estado (`listo`, `enCurso`, `pausado`, `completado`), cancela de inmediato cualquier temporizador activo y restaura `indice = 0` y `estadoReproduccion = listo`.
  - `avanzarPaso()` / `retrocederPaso()`: disponibles para avance/retroceso manual accesible; si el usuario navega manualmente mientras estaba `enCurso`, se pausa limpiamente el temporizador automático en la nueva etapa para que el usuario pueda leerla sin que un tick automático se la cambie de golpe (especialmente valioso con TalkBack/VoiceOver); al llegar al paso 5 mediante tick automático o avance manual, pasa a `completado` y cancela el temporizador.
  - `ref.onDispose`: cancela siempre el `Timer` activo para garantizar cero fugas de memoria o callbacks tras cerrar pantalla.
- **Justificación**: Cero paquetes nuevos (`dart:async` estándar), 100 % determinista en pruebas unitarias/widgets mediante `TimerFactory` falsa o `fakeAsync`, y completamente respetuoso con lectores de pantalla.

### 5. Accesibilidad móvil (`Semantics`, `liveRegion`, `320×640` al `200%`, `SafeArea`)

- **Decisión**:
  - Reutilizar `IndicadorEstadoDato`, `EstadoPantalla`, `BadgeFunda` y `ColoresEstado` de `001`–`003`, garantizando que todo estado combine icono + texto + color.
  - En `VistaSimulacionDemo`, colocar el distintivo persistente `"Simulación · Demo · Dato de ejemplo"` fuera de la zona mutable, siempre anclado arriba de la vista demo, y usar `Semantics(liveRegion: true)` únicamente en una cabecera resumida de estado/paso de la simulación (por ejemplo, `"Simulación en curso. Paso 3 de 5: ..."`), evitando envolver todo el árbol de botones en `liveRegion` para no reiniciar el foco de TalkBack/VoiceOver cada 3 segundos.
  - Todos los botones (`Iniciar`, `Pausar`, `Reanudar`, `Reiniciar`, `Paso anterior`, `Siguiente paso`, `Reintentar`, selector de modos) cumplen `minimumSize: Size(48, 48)` (ya configurado globalmente en `TemaApp`, más `ConstrainedBox(minHeight: 48)` donde aplique) y usan `Wrap` / columna vertical adaptable para evitar desbordes horizontales a `textScaler: 2.0` en viewport `320×640`.
- **Alternativas descartadas**:
  - `SegmentedButton` de ancho rígido en una sola fila sin adaptación: a escala `200%` en `320 px` de ancho puede recortar texto; en su lugar, usar un selector accesible de dos botones (`Estado real` / `Simulación (Demo)`) que se apila automáticamente o ajusta con `Wrap` / `LayoutBuilder` manteniendo `minHeight: 48` y sin recorte horizontal.

### 6. Estrategia de pruebas unitarias, de widgets, integración y emulador

- **Decisión**:
  - **Unitarias (`test/features/recorrido/`)**:
    - `fiabilidad_recorrido_test.dart`: umbral exacto de 2 horas (1 h 59 m vigente vs 2 h 01 m vencido), `validoHasta` anterior a 2 h, fecha futura > 15 min → `incompleto`, falta de cualquiera de los 4 obligatorios → `incompleto`, campos opcionales ausentes permitidos, `noConfirmado`, evaluación consistente en hora ECT (UTC-5).
    - `recorrido_firestore_mapper_test.dart`: parseo seguro sin `dynamic` inseguro, tolerancia de `Timestamp`/`DateTime`/`String`, descarte de estimaciones inválidas, manejo de `sin_seguimiento_en_vivo`.
    - `recorrido_oficial_repository_test.dart`: `FakeFirebaseFirestore` + `LectorRecorridoFirestore` simulando `Source.server` OK, timeout 10 s → caché, `unavailable` → caché vs `SinConexionSinDatos`, `!exists` / `!activo` → `SinSeguimientoPublicado`, `isFromCache` → `OrigenDato.cache`.
    - `simulacion_recorrido_controller_test.dart`: máquina de estados completa (`listo` → `enCurso` → `pausado` → `enCurso` → `completado` → `reiniciar`), ticks deterministas cada 3 s, toques repetidos, paso manual anterior/siguiente, `dispose` limpia timer, verificación de aislamiento (cero llamadas a Firestore/prefs/notificaciones).
    - `recorrido_oficial_controller_test.dart`: cambio de barrio A → barrio B con invalidación de peticiones en vuelo (`_solicitudActiva`), estado `SinBarrioActivo`, correlación opcional con `002`.
  - **Widgets y accesibilidad (`test/features/recorrido/presentation/`)**:
    - `estado_recorrido_screen_test.dart`: los 10 estados de la vista real, selector `"Estado real"` vs `"Simulación (Demo)"`, etiqueta persistente `"Simulación / Demo / Dato de ejemplo"`, inicio/pausa/reanudación/reinicio/paso manual, y comprobación de que barrio (`001`), horarios (`002`) y recordatorios (`004`) permanecen intactos.
    - `tarjeta_resumen_recorrido_test.dart`: resumen honesto en `BarrioActivoScreen` y acceso desde `SeleccionBarrioScreen`.
    - `accesibilidad_recorrido_test.dart`: pruebas con `MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0))`, verificación de áreas táctiles ≥ `48×48 dp`, `Semantics` / `liveRegion` y ausencia de `RenderFlex overflow`.
  - **Emulador Firebase (`firebase/test/firestore.rules.test.js` + `integration_test/estado_recorrido_flow_test.dart`)**:
    - Añadir casos en `firestore.rules.test.js` verificando `assertSucceeds` para `get` anónimo en `/estados_recorrido/{barrioId}` y `assertFails` para `list`, `set`, `update`, `delete` (anónimo y autenticado).
    - Añadir prueba de flujo completo en `integration_test/estado_recorrido_flow_test.dart` cubriendo cambio real ↔ demo, cambio de barrio y aislamiento total.
