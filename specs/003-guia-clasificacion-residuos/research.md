# Research: Guía oficial de clasificación de residuos por tipo de funda

**Feature**: `003-guia-clasificacion-residuos` | **Date**: 2026-12-03 | **Plan**: [plan.md](./plan.md)

Este documento resuelve las decisiones técnicas para implementar `003-guia-clasificacion-residuos` sobre la base de `001-seleccion-barrio-y-base-datos`, `002-horarios-y-funda-por-barrio` y la Constitución v2.1.0.

---

## R1. Colecciones `guia_fundas` y `residuos_clasificados` en Cloud Firestore

- **Decision**: Incorporar dos colecciones raíz de catálogo institucional en modo solo lectura:
  1. `/guia_fundas/{fundaId}`: categorías oficiales por tipo/color de funda (y categoría de manejo especial cuando exista publicada, con `esManejoEspecial: true`), incluyendo `nombreFunda`, `claveColorFunda`, `esManejoEspecial`, `orden`, `resumen`, `residuosIncluidos[]` ("Sí va"), `residuosExcluidos[]` ("No va"), `indicaciones`, `estadoConfirmacion`, `fuente`, `actualizadoEl` y `activo`.
  2. `/residuos_clasificados/{residuoId}`: catálogo de residuos cotidianos consultables mediante búsqueda (`nombre`, `palabrasClave[]`, `disposicion` ∈ `{en_funda, manejo_especial, sin_confirmacion}`, `guiaFundaId`, `nombreFunda`, `claveColorFunda`, `nota`, `estadoConfirmacion`, `fuente`, `actualizadoEl`, `activo`).
- **Rationale**: Ambos catálogos son institucionales, compartidos para toda Loja y pequeños (~4–8 categorías y ~30–200 ítems de residuos). Consultar ambos en paralelo con `where('activo', isEqualTo: true)` permite descargar y cachear offline toda la guía en una única carga inicial (`Source.server` con timeout de 10 s → respaldo `Source.cache`) y ejecutar búsquedas instantáneas y tolerantes offline con `normalizarTexto()` sin depender de servicios externos ni roundtrips por cada pulsación.
- **Alternatives considered**:
  - *Consultas por palabra clave directamente a Firestore por cada búsqueda*: Firestore no soporta búsqueda por subcadenas ni tolerancia a tildes (`normalizarTexto`) y fallaría sin conexión para términos no consultados previamente.
  - *Embeber todos los residuos dentro de cada documento de `guia_fundas`*: dificulta gestionar residuos de manejo especial, ítems pendientes de confirmación municipal (`no_confirmado` sin funda asignada) y metadatos individuales de fuente/actualización.

## R2. Vinculación contextual desde fundas de `002` y manejo de fundas sin guía

- **Decision**: Definir un objeto ligero `FiltroGuiaInicial({String? claveColorFunda, String? nombreFunda})` al navegar desde `TarjetaProximaRecoleccion` o `ListaTurnosSemanales` hacia `/guia-residuos`:
  1. Buscar coincidencia en categorías activas no especiales por `claveColorFunda` normalizada (cuando no sea nula ni `"otra"`).
  2. Si no coincide por clave, buscar coincidencia exacta tras `normalizarTexto()` contra `GuiaFunda.nombreFunda`.
  3. Si la categoría coincide y está **confirmada**: desplegarla y enfocarla automáticamente (`estaExpandidaInicialmente = true`).
  4. Si la categoría coincide pero su estado es `no_confirmado` (aclaración Q2): mostrar en la parte superior el aviso `"Esta categoría aún está pendiente de confirmación municipal."` sin desplegar reglas categóricas.
  5. Si ninguna categoría coincide (caso borde de tipo nuevo en `002` sin guía en `003`): mostrar el banner contextual `"Aún no hay guía detallada confirmada para «$nombreFunda»."` permitiendo explorar libremente las categorías confirmadas debajo, sin copiar ni asignar otra funda distinta.
- **Rationale**: Mantiene desacopladas las colecciones `/horarios_barrio` (`002`) y `/guia_fundas` (`003`), soporta nombres municipales evolutivos y garantiza cero extrapolación entre fundas.
- **Alternatives considered**: Acoplar un ID obligatorio en `horarios_barrio`; requeriría modificar documentos existentes de `002` y no cubriría fundas antiguas o recién creadas sin guía.

## R3. Reglas de fiabilidad (`90 días`, `no_confirmado`, `incompleto`) y ocultamiento categórico

- **Decision**: Reutilizar `enum Fiabilidad` (`incompleto`, `noConfirmado`, `vencido`, `vigente`) y `OrigenDato` (`servidor`, `cache`) de `001`. Definir en `lib/features/guia_residuos/domain/fiabilidad_guia.dart` la constante `umbralVigenciaGuia = Duration(days: 90)` (aclaración Q5) y dos evaluadores puros (`evaluarFiabilidadCategoria` y `evaluarFiabilidadResiduo`) con orden estricto:
  - **Prioridad 1 — `noConfirmado`**: si `estadoConfirmacion != EstadoConfirmacion.confirmado` (o `disposicion == DisposicionResiduo.sinClasificacionConfirmada` en ítems). Por aclaración Q2 y Principio V constitucional, la UI **solo muestra identificación + aviso `"Pendiente de confirmación municipal"` + fuente/fecha si existen**, ocultando por completo funda asignada, nota categórica y listas `"Sí va"` / `"No va"`.
  - **Prioridad 2 — `incompleto`**: si falta `fuente` o `actualizadoEl`, si `actualizadoEl > ahora + 1 día`, si una categoría confirmada omite `residuosIncluidos` o `residuosExcluidos`, o si un ítem `enFunda` confirmado omite `nombreFunda`. Se muestran los datos válidos disponibles junto con `"Información incompleta o sin confirmar"` (sin autocompletar campos ausentes).
  - **Prioridad 3 — `vencido`**: si `ahoraUtc - actualizadoEl > Duration(days: 90)`. La guía y los resultados siguen visibles con `"Información vencida: puede haber cambiado"` (aclaración Q5).
  - **Prioridad 4 — `vigente`**: en todo otro caso.
  - Además, si un ítem `enFunda` apunta a un `guiaFundaId` presente en el catálogo cuyo estado es `noConfirmado`, se degrada también a `noConfirmado` para evitar contradicciones entre vistas.
- **Rationale**: Poner `noConfirmado` como prioridad 1 evita ocultar registros no confirmados bajo el rótulo `"Información incompleta"` cuando simplemente están pendientes de aprobación oficial sin listas publicadas aún, y asegura cumplimiento estricto de Q2.
- **Alternatives considered**: Mostrar listas preliminares en categorías `no_confirmado`; descartado explícitamente en aclaración Q2.

## R4. Categoría de "Manejo especial" y buscador tolerante (`BuscadorResiduos`)

- **Decision**:
  - **Sección `"Manejo especial (no en fundas domiciliarias)"` (aclaración Q4)**: Si existe un documento publicado con `esManejoEspecial == true` en `/guia_fundas`, se presenta como tarjeta/categoría propia con estilo ámbar distintivo (`warning_amber_rounded`), listas de ítems especiales e indicaciones oficiales. Si no hay documento explícito en `/guia_fundas` pero sí hay ítems confirmados con `disposicion == DisposicionResiduo.manejoEspecial`, la capa de aplicación compone únicamente con esos ítems reales la tarjeta `"Manejo especial (no en fundas domiciliarias)"` preservando su fuente, fecha y fiabilidad reales; si no hay ni documento ni ítems especiales, la tarjeta no se muestra.
  - **Buscador tolerante (`BuscadorResiduos`)**: Reutiliza `normalizarTexto()` de `lib/core/texto/normalizar_texto.dart`. Cuando la consulta normalizada no está vacía, busca coincidencias en `nombre` y `palabrasClave` aceptando tanto subcadena continua como presencia de todas las palabras de la consulta en el conjunto `nombre + palabrasClave`, ordenando primero coincidencias iniciales de `nombre` y luego alfabéticamente. Si no hay coincidencias, muestra un estado explícito sin clasificación confirmada con botón `"Limpiar búsqueda"` y acceso a las categorías confirmadas.
- **Rationale**: Cero paquetes nuevos, respuesta instantánea y sin falsos positivos al exigir coincidencia de palabras reales registradas en la fuente oficial.
- **Alternatives considered**: Coincidencia difusa (*fuzzy/Levenshtein*); descartada por riesgo de sugerir una funda errónea ante palabras parecidas (Principio V).

## R5. Navegación, pantalla dedicada y compatibilidad con `001` y `002`

- **Decision**:
  - Añadir la ruta `EcoRutaApp.rutaGuiaResiduos = '/guia-residuos'` en `lib/app.dart` aceptando `FiltroGuiaInicial?` en `RouteSettings.arguments`.
  - **Entradas generales (aclaración Q1)**:
    1. En `SeleccionBarrioScreen` (`_BannerFuncionesDependientesSinBarrio`): junto al botón deshabilitado `"Horarios, funda y recordatorios"` (conservado intacto para `001 FR-002a`) dentro de un `Wrap`, añadir el botón habilitado `"Guía oficial de residuos"` (`Key('boton_abrir_guia_sin_barrio')`). Usar `Wrap` mantiene la altura actual en tablet/pruebas y evita desbordes en `320×640` al 200%.
    2. En `BarrioActivoScreen` (`_VistaBarrioConfirmado` y estados `BarrioNoVerificable` / `BarrioYaNoVigente`): añadir el botón `"Guía oficial de residuos y fundas"` (`Key('boton_abrir_guia_activo')`) después de la acción de barrio para no desplazar la posición de `boton_cambiar_barrio`.
  - **Entrada contextual desde `002` (aclaración Q1/Q3)**: En `BadgeFunda` (opcional `VoidCallback? onTap`), `TarjetaProximaRecoleccion` y `ListaTurnosSemanales` pasar `onConsultarFunda` para abrir `/guia-residuos` con `FiltroGuiaInicial` cuando `nombreFunda` sea no nulo/no vacío, garantizando área táctil mínima ≥ 48 dp y `Semantics` claro.
- **Rationale**: Respeta todas las pruebas vigentes de `001` y `002`, cumple Q1 y Q3 en una pantalla dedicada vertical y mantiene una navegación simple sin pestañas adicionales.
- **Alternatives considered**: Añadir `BottomNavigationBar` o pestañas globales; innecesario para el flujo actual (YAGNI).

## R6. Reglas de seguridad (`firestore.rules`) y semilla del emulador

- **Decision**: Extender `firestore.rules` permitiendo `allow get, list: if true; allow write: if false;` en `/guia_fundas/{fundaId}` y `/residuos_clasificados/{residuoId}` (catálogos ciudadanos sin datos personales, bloqueando cualquier escritura desde cliente), ampliar `firebase/test/firestore.rules.test.js` y agregar `firebase/seed/guia_fundas.seed.json` y `firebase/seed/residuos_clasificados.seed.json` en `firebase/seed/cargar_semilla.js` solo contra `FIRESTORE_EMULATOR_HOST`.
- **Rationale**: Mismo estándar de mínimo privilegio que `/barrios` en `001`, con verificación automática en emulador y separación estricta entre semilla demo y producción.
- **Alternatives considered**: Permitir `get` solamente sin `list`; impracticable para consultar y buscar localmente el catálogo de residuos sin conexión.
