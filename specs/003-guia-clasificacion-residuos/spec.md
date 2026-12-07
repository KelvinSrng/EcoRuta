# Feature Specification: Guía oficial de clasificación de residuos por tipo de funda

**Feature Branch**: `003-guia-clasificacion-residuos`
**Created**: 2026-11-26
**Status**: Draft
**Input**: User description: "003-guia-clasificacion-residuos Guía oficial de clasificación de residuos por tipo de funda en Loja para EcoRuta Loja. La persona usuaria debe poder consultar qué residuos van y cuáles no van en cada tipo o color de funda utilizado en Loja (por ejemplo orgánica/verde, reciclable/azul, no aprovechable/negra u otros tipos oficiales publicados) y buscar residuos cotidianos por nombre o palabra clave (tolerante a mayúsculas, tildes y espacios) para saber rápidamente en qué funda depositarlos o si requieren manejo especial. Debe poder abrirse tanto desde la vista principal del barrio activo (incluyendo acceso contextual desde el tipo de funda mostrado en horarios de 002) como de forma general sin exigir cuenta, inicio de sesión ni permiso de ubicación. Toda guía o ítem mostrado desde Cloud Firestore debe indicar la fuente oficial del Municipio de Loja y su fecha de última actualización, distinguir explícitamente entre datos confirmados vigentes, datos guardados sin conexión (caché), registros vencidos e información incompleta o pendiente de confirmación municipal, y nunca emitir una instrucción categórica ni inventar categorías cuando un residuo buscado no figure o no tenga clasificación confirmada (tampoco mezclar datos demo/simulados como guía real). Debe contemplar estados claros de carga, error o espera máxima de 10 s, sin conexión con/sin caché, búsqueda sin resultados o sin clasificación confirmada, en español local de Loja, diseñado móvil primero con icono + texto + color (sin depender solo del color) y operable con lector de pantalla y texto ampliado. Quedan fuera de alcance los recordatorios locales (004), el estado o simulación del recorrido del camión (005), reconocimiento por cámara/IA y cuentas de usuario."

## Clarifications

### Session 2026-12-03

- Q: ¿Desde qué pantallas debe estar disponible el acceso general a la guía de clasificación de residuos? → A: Acceso general visible desde ambas pantallas (`"Elige tu barrio"` y `"Tu barrio en Loja"`), además del acceso contextual directo al tocar cada funda en próxima recolección o calendario semanal (`002`).
- Q: Cuando un residuo o una categoría de funda conste como no confirmado por el municipio, ¿qué debe mostrar la interfaz? → A: Mostrar el nombre del residuo o categoría con el aviso visible `"Pendiente de confirmación municipal"` (y fuente/fecha si constan), ocultando cualquier asignación de funda o listas categóricas de `"Sí va"` / `"No va"` hasta tener confirmación oficial.
- Q: ¿Cómo debe estructurarse la interfaz y navegación para consultar la guía? → A: Una pantalla dedicada de guía con buscador arriba y categorías expandibles o enfocables en un único desplazamiento vertical, abierta en modo general o enfocando la funda tocada desde `002`.
- Q: ¿Cómo deben mostrarse los residuos de manejo especial cuando la persona explora las categorías sin usar el buscador? → A: Incluir una categoría/tarjeta visible propia de `"Manejo especial (no en fundas domiciliarias)"` junto a las categorías de fundas cuando existan registros oficiales publicados, además de destacarse en el buscador.
- Q: ¿Tras cuántos días desde su última actualización debe marcarse un registro de la guía como vencido? → A: 90 días desde su última actualización, manteniendo visible la guía acompañada de la advertencia `"Información vencida: puede haber cambiado"`.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Consulta oficial por tipo de funda (qué va y qué no va) (Priority: P1)

Una persona en Loja está separando los residuos en su hogar y necesita comprobar qué desechos corresponden a la funda que va a sacar (por ejemplo, verde/orgánica, azul/reciclable, negra/no aprovechable u otro tipo publicado oficialmente) y qué elementos debe evitar mezclar en ella. Puede abrir la guía directamente desde el tipo de funda mostrado en su barrio activo o acceder de forma general a todas las categorías publicadas, sin registrarse, sin iniciar sesión y sin activar ubicación. Para cada tipo de funda visualiza el nombre oficial, icono y color de apoyo, la lista clara de residuos que **sí van**, los residuos que **no van**, indicaciones oficiales de preparación si constan en el registro municipal, la fuente oficial y la fecha de última actualización.

**Why this priority**: Evitar errores al separar residuos y entender rápidamente qué entra o no entra en cada funda reduce mezclas indebidas, rechazos de recolección y multas municipales.

**Independent Test**: Abrir la guía de forma general o desde la vista de un barrio activo con categorías oficiales cargadas y comprobar que liste cada tipo de funda con su identificador visual (texto + icono + color), lo que sí va, lo que no va, la fuente oficial y la fecha de última actualización; además comprobar que al entrar desde una funda específica mostrada en los horarios del barrio, se abra contextualmente la categoría correspondiente.

**Acceptance Scenarios**:

1. **Given** una persona usuaria que abre la guía de clasificación de residuos de forma general sin cuenta ni permisos de ubicación, **When** consulta el listado de categorías oficiales, **Then** visualiza los tipos de funda publicados en Loja (así como la sección de manejo especial si existen ítems oficiales publicados) expresados con nombre oficial, icono y color de apoyo, junto con sus respectivas listas de qué residuos sí van y cuáles no van, la fuente oficial municipal y la fecha de actualización.
2. **Given** una persona usuaria que visualiza en la pantalla de su barrio activo la próxima recolección o el calendario semanal con una funda concreta (por ejemplo, `"Funda azul (reciclables)"`), **When** activa el acceso contextual hacia la guía desde esa funda, **Then** se abre la guía enfocando directamente la categoría correspondiente a esa funda para mostrar qué va y qué no va en ella.
3. **Given** un tipo de funda referenciado desde el calendario del barrio que todavía no posee una ficha de guía publicada o confirmada en la fuente oficial, **When** la persona intenta consultar su detalle, **Then** el sistema indica explícitamente que dicha categoría está pendiente de confirmación municipal en lugar de copiar o mostrar las reglas de otra funda distinta.

---

### User Story 2 - Buscador cotidiano de residuos y manejo responsable sin inventar respuestas (Priority: P1)

Cuando una persona tiene en la mano un residuo concreto y duda en qué funda depositarlo (por ejemplo, cáscaras, botellas plásticas, cartón mojado, papel higiénico o pilas usadas), escribe su nombre o una palabra clave en el buscador de la guía (sin preocuparse por tildes, mayúsculas o espacios sobrantes). Si el residuo consta con clasificación oficial confirmada, ve de inmediato la funda correspondiente (con texto, icono y color), recomendaciones prácticas registradas en la fuente municipal (como limpiar o secar envases) y su trazabilidad; si requiere manejo especial fuera de la recolección domiciliaria común, recibe esa advertencia explícita; y si el residuo no existe en la guía o está pendiente de confirmación municipal, el sistema lo advierte con claridad sin inventar una funda ni dar una orden categórica.

**Why this priority**: En el uso diario resulta mucho más rápido buscar un residuo puntual ("cartón con grasa", "vidrio", "pilas") que leer listas completas por categoría; responder con honestidad ante dudas o vacíos protege la confianza ciudadana.

**Independent Test**: Ingresar búsquedas de residuos confirmados (con y sin tildes, mayúsculas o espacios), un residuo de manejo especial oficial y un residuo inexistente o pendiente de confirmación municipal; verificar que cada caso muestre exactamente la clasificación oficial con su fuente/fecha o un aviso explícito de que no tiene clasificación confirmada, sin inventar recomendaciones.

**Acceptance Scenarios**:

1. **Given** un catálogo oficial cargado en la guía de residuos, **When** la persona busca un residuo cotidiano escribiendo sin tildes o con mayúsculas y espacios extra (por ejemplo, `"  CASCARAS "` o `"botella plastica"`), **Then** el buscador encuentra la coincidencia registrada, muestra la funda oficial correspondiente mediante texto + icono + color, señala cualquier condición de separación publicada, y exhibe fuente y fecha de actualización.
2. **Given** un residuo registrado oficialmente como de manejo especial que no debe colocarse en las fundas domiciliarias regulares (por ejemplo, pilas, aceite usado o desechos peligrosos según conste en la fuente municipal), **When** la persona consulta ese ítem, **Then** la ficha destaca de forma inequívoca la advertencia de manejo especial (con icono y texto, no solo color) indicando la orientación oficial publicada sin asignarlo silenciosamente a una funda común.
3. **Given** que la persona busca un residuo que no aparece en la guía publicada o cuyo registro municipal figura como pendiente de confirmación, **When** revisa el resultado, **Then** la aplicación indica explícitamente que no cuenta con una clasificación municipal confirmada para ese residuo, oculta cualquier asignación de funda no confirmada, se abstiene de emitir una instrucción categórica de en qué funda depositarlo y ofrece limpiar la búsqueda o explorar las categorías confirmadas disponibles.

---

### User Story 3 - Trazabilidad, acceso sin conexión y estados de datos vencidos o incompletos (Priority: P2)

Cuando la persona usuaria consulta la guía en lugares con mala señal o sin internet, o cuando los registros municipales superan el umbral de vigencia, están marcados como no confirmados o tienen información incompleta, la aplicación comunica con transparencia el estado real de los datos. Si existe una copia guardada sin conexión en el teléfono, permite seguir consultando categorías y residuos advirtiendo de forma persistente que corresponde a datos guardados sin conexión con su fuente y fecha original; si no hay datos guardados ni conexión o si la consulta falla, presenta un estado claro en español de Loja con acción útil para reintentar, sin rellenar con ejemplos simulados.

**Why this priority**: La consulta muchas veces ocurre junto a los tachos o en la vía pública sin buena conectividad; distinguir datos vigentes, caché sin conexión y registros vencidos o incompletos evita errores graves de separación.

**Independent Test**: Simular consulta con carga en curso, fallo o tiempo de espera agotado (10 s), modo sin conexión con y sin datos en caché, categorías o ítems con más de 90 días desde su última actualización, registros marcados como no confirmados y registros incompletos (sin fuente, sin fecha o sin funda asignada); comprobar que en todos los escenarios aparezcan mensajes comprensibles en español de Loja con icono + texto + color de apoyo y acciones útiles para continuar.

**Acceptance Scenarios**:

1. **Given** que el dispositivo se encuentra sin conexión pero ya consultó la guía anteriormente y conserva una copia local (caché), **When** la persona abre la guía o busca un residuo, **Then** muestra los datos guardados junto con un indicador visible persistente `"Datos guardados sin conexión"` (icono + texto), manteniendo la fuente oficial y la fecha original de actualización y ofreciendo un botón para `"Reintentar"`.
2. **Given** que el dispositivo está sin conexión y no existe copia guardada en el teléfono, **When** la persona abre la guía, **Then** muestra un aviso claro de falta de conexión indicando que aún no hay guía guardada localmente junto con `"Reintentar"`, sin mostrar datos ficticios ni ejemplos simulados.
3. **Given** que la guía, una categoría o un ítem supera los 90 días desde su última actualización, tiene estado no confirmado por el municipio o carece de fuente oficial, fecha de actualización o regla esencial de funda, **When** la persona lo consulta, **Then** muestra visiblemente la advertencia correspondiente (`"Información vencida: puede haber cambiado"`, `"Pendiente de confirmación municipal"` o `"Información incompleta o sin confirmar"`) sin inventar ni autocompletar campos ausentes.
4. **Given** un fallo temporal del servicio o demora prolongada durante la consulta, **When** transcurre el límite máximo de 10 segundos sin respuesta, **Then** la espera finaliza automáticamente pasando a mostrar la copia en caché (identificada como tal) o un estado de error claro con acción para `"Reintentar"`.

---

### Edge Cases

- **Acceso sin barrio seleccionado todavía**: Si la persona abre la aplicación por primera vez (sin barrio elegido) o desde un acceso general antes de configurar su barrio, la guía general oficial de clasificación de residuos para Loja debe poder consultarse sin exigir primero la selección de barrio, siempre que no se asuma ningún horario ni regla exclusiva de un barrio no seleccionado.
- **Acceso contextual desde un barrio cuyo tipo de funda es nuevo o no está catalogado**: Si en el calendario del barrio (`002`) aparece un nombre de funda que no coincide con ninguna categoría publicada en la guía (`003`), la aplicación debe mostrar claramente que esa funda no tiene guía detallada confirmada aún y ofrecer explorar todas las categorías disponibles en lugar de asignar otra funda arbitrariamente.
- **Residuos que cambian de funda según su estado (limpio vs. contaminado)**: Si la fuente oficial registra por separado variantes de un mismo material (por ejemplo, papel/cartón limpio frente a papel o cartón sucio con grasa), la búsqueda debe mostrar ambos resultados de forma distinguible con su respectiva advertencia oficial para evitar mezclas.
- **Búsqueda con caracteres especiales, espacios y tildes**: Consultas como `"  CARTON "`, `"plastico"`, `"ñame"` o `"cáscaras"` deben normalizarse tolerando mayúsculas, tildes y espacios sobrantes sin alterar los nombres oficiales mostrados.
- **Registros incompletos o catálogo vacío**: Si una categoría carece de listas publicadas o un registro omite fuente oficial o fecha de actualización, debe etiquetarse como `"Información incompleta o sin confirmar"` sin sustituir la fecha faltante por la fecha actual del dispositivo; si el catálogo completo no tiene registros válidos, mostrar estado informativo vacío con opción de reintentar, nunca datos simulados.
- **Pantallas pequeñas y texto ampliado por accesibilidad**: En dispositivos con ancho reducido y texto ampliado al 200%, los listados de `"Sí va"` y `"No va"`, distintivos de funda, avisos de estado, resultados de búsqueda y botones deben adaptarse en una sola columna sin desbordes horizontales ni textos recortados, manteniendo áreas táctiles cómodas y lectura ordenada mediante lector de pantalla.

## Requirements *(mandatory)*

### Functional Requirements

#### Consulta por funda y buscador de residuos

- **FR-001**: El sistema DEBE presentar la guía oficial de clasificación en una vista dedicada con buscador en la parte superior y categorías expandibles por tipo/color de funda en un único desplazamiento vertical, indicando claramente para cada categoría los residuos que **sí van**, los residuos que **no van** y las indicaciones operativas de separación si figuran en la fuente oficial; al abrirse contextualmente desde una funda de `002`, esa categoría debe mostrarse enfocada y desplegada inicialmente.
- **FR-002**: El sistema DEBE ofrecer un acceso general visible a la guía tanto desde la pantalla de selección de barrio (`"Elige tu barrio"`) como desde la vista del barrio activo (`"Tu barrio en Loja"`), además de un acceso contextual directo al tocar o activar cualquier tipo de funda en la próxima recolección o calendario semanal de `002`, sin exigir selección previa de barrio, creación de cuenta, inicio de sesión ni permiso de ubicación.
- **FR-003**: El sistema DEBE incluir un buscador de residuos por nombre cotidiano o palabras clave registradas en la fuente oficial, tolerante a mayúsculas, minúsculas, tildes y espacios iniciales o finales, mostrando para cada coincidencia el tipo/color de funda asignado o su condición de manejo especial.
- **FR-004**: Cuando la guía oficial registre residuos de manejo especial que no deben depositarse en las fundas de recolección domiciliaria regular, el sistema DEBE presentarlos tanto en una categoría/tarjeta visible propia (`"Manejo especial (no en fundas domiciliarias)"`) dentro de la exploración general como en los resultados del buscador, con advertencia destacada mediante icono, texto y color de apoyo indicando la disposición oficial registrada y evitando asociarlos silenciosamente a una funda domiciliaria común.

#### Trazabilidad, rigor informativo y prohibición de respuestas inventadas

- **FR-005**: Toda categoría de funda y todo residuo mostrado en la guía DEBE exhibir de forma visible la fuente oficial municipal que lo respalda y la fecha de última actualización del registro.
- **FR-006**: Cuando un residuo buscado no figure en el catálogo oficial o cuando una categoría o residuo conste como no confirmado por el Municipio de Loja, el sistema DEBE mostrar únicamente su identificación (si existe) junto con el aviso explícito (`"Pendiente de confirmación municipal"` o aviso claro de sin clasificación confirmada) y su fuente/fecha si constan, ocultando cualquier funda asignada o listas categóricas de `"Sí va"` / `"No va"`; tiene estrictamente PROHIBIDO inventar categorías, extrapolar reglas de otra funda o emitir instrucciones categóricas sin confirmación oficial.
- **FR-007**: El sistema DEBE distinguir de forma explícita e inequívoca entre:
  - guía municipal confirmada y vigente,
  - datos guardados localmente sin conexión (`"Datos guardados sin conexión"`),
  - información vencida (> 90 días desde su última actualización, manteniendo visibles los registros confirmados junto con `"Información vencida: puede haber cambiado"`), pendiente de confirmación municipal o incompleta (`"Pendiente de confirmación municipal"`, `"Información incompleta o sin confirmar"`).
- **FR-008**: Cuando los datos mostrados provengan de la copia guardada sin conexión (caché), la interfaz DEBE indicarlo de manera persistente conservando exactamente la fuente oficial y la fecha de actualización original del registro, nunca la fecha actual del teléfono.
- **FR-009**: Cuando falten campos esenciales en un registro (como fuente oficial, fecha de actualización, lista de residuos o asignación de funda), el sistema DEBE mantener visibles los datos válidos disponibles junto con la advertencia `"Información incompleta o sin confirmar"` y nunca autocompletar ni inventar los datos ausentes.
- **FR-010**: Esta funcionalidad NO DEBE incluir ni mezclar datos de demostración, ejemplo o simulación como si constituyeran la guía municipal oficial vigente.

#### Estados de interfaz, accesibilidad e idioma

- **FR-011**: El sistema DEBE presentar mensajes claros en español natural de Loja, junto con al menos una acción útil para continuar (reintentar, limpiar búsqueda o volver a categorías), en todos los siguientes estados:
  1. Cargando la guía de clasificación,
  2. Error de consulta o tiempo de espera agotado (límite máximo de 10 segundos antes de finalizar la espera y pasar a caché o error accionable),
  3. Sin conexión con copia guardada en caché disponible,
  4. Sin conexión y sin copia en caché disponible,
  5. Búsqueda sin resultados o residuo sin clasificación municipal confirmada,
  6. Catálogo vacío, vencido, no confirmado o incompleto.
- **FR-012**: Todo distintivo de tipo/color de funda, indicación de manejo permitido/prohibido/especial y aviso de fiabilidad o estado DEBE combinar color con texto descriptivo e icono o símbolo visible, sin depender nunca únicamente del color para transmitir significado.
- **FR-013**: Toda la experiencia de consulta y búsqueda de la guía DEBE estar diseñada para teléfonos móviles (diseño adaptable vertical de una columna, áreas táctiles cómodas y respeto de zonas seguras) y ser completamente operable mediante lector de pantalla, anunciando en orden lógico el título, la búsqueda, las categorías o resultados, las listas de qué va y qué no va, los avisos de estado/trazabilidad y las acciones.

#### Alcance, exclusiones y fuentes de datos

- **FR-014**: **Alcance incluido**: Consulta ciudadana por categoría/funda (qué va, qué no va y recomendaciones oficiales), acceso general y contextual desde la funda del barrio activo (`002`), buscador tolerante de residuos, manejo explícito de residuos especiales y sin clasificación confirmada, trazabilidad de fuente/fecha, soporte sin conexión desde caché local y cobertura completa de estados de excepción y accesibilidad.
- **FR-015**: **Exclusiones explícitas de esta especificación**: No incluye selección o persistencia de barrios (`001-seleccion-barrio-y-base-datos`), horarios ni programación semanal de recolección (`002-horarios-y-funda-por-barrio`), recordatorios locales ni solicitud de permisos de notificación (`004-recordatorios-locales`), estado o simulación del recorrido del camión recolector (`005-estado-recorrido-y-simulacion`), reconocimiento visual por cámara/IA, ni cuentas o perfiles de usuario.
- **FR-016**: **Fuentes de datos declaradas**: Las categorías de fundas y las reglas/ítems oficiales de clasificación de residuos provienen exclusivamente de registros institucionales del Municipio de Loja consultados de forma remota con respaldo automático en caché local para lectura sin conexión; no se emplean fuentes de simulación ni se almacenan datos personales de la persona usuaria en esta funcionalidad.

### Key Entities *(include if feature involves data)*

- **Categoría de Guía por Funda (`GuiaFunda`)**: Representa las reglas oficiales asociadas a un tipo o color de funda utilizado en Loja. Atributos esenciales: identificador de categoría, clave visual opcional y nombre oficial de la funda, resumen descriptivo, lista de ejemplos de residuos que **sí van**, lista de residuos que **no van**, recomendaciones operativas oficiales (opcional), fuente oficial municipal, fecha de última actualización, estado de confirmación municipal y estado de vigencia.
- **Ítem de Residuo Clasificado (`ResiduoClasificado`)**: Representa un residuo cotidiano consultable mediante el buscador de la guía. Atributos esenciales: identificador, nombre común oficial, palabras clave o términos cotidianos registrados en la fuente oficial, tipo de disposición (`en funda asignada`, `manejo especial`, `sin clasificación confirmada`), referencia opcional a la categoría de funda correspondiente (con su nombre y clave visual), nota aclaratoria oficial (por ejemplo condición de limpieza o separación), fuente oficial, fecha de última actualización y estado de confirmación/vigencia.
- **Estado de Consulta de la Guía (`EstadoGuiaResiduos`)**: Representa la condición verificable de disponibilidad y fiabilidad bajo la cual se presenta la guía o el resultado de búsqueda (vigente en línea, guardado sin conexión/caché, vencido, no confirmado, incompleto, sin datos publicados, cargando o error), asegurando transparencia constante hacia la ciudadanía.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 100% de las personas usuarias de prueba logra identificar qué va y qué no va en la funda de su interés —ya sea buscando un residuo cotidiano o abriendo una categoría desde la vista principal o desde una funda de su barrio— en menos de 10 segundos y sin crear cuenta ni conceder permiso de ubicación.
- **SC-002**: El 100% de las categorías y fichas de residuos mostradas exhibe de forma visible la fuente oficial del Municipio de Loja y la fecha de última actualización (si constan en el registro) junto con la identificación del tipo de funda asignada o condición aplicable (`manejo especial` o `pendiente de confirmación municipal`) mediante texto + icono + color.
- **SC-003**: En el 100% de las pruebas con residuos inexistentes, ambiguos no confirmados o categorías sin confirmación municipal, la aplicación comunica explícitamente la ausencia de confirmación oficial y produce cero instrucciones categóricas inventadas o extrapoladas.
- **SC-004**: En el 100% de los escenarios de prueba sin conexión (con caché y sin caché), fallo o demora prolongada (≤ 10 s), datos vencidos (> 90 días) y registros incompletos, se muestra un mensaje comprensible en español de Loja con indicador multimodal (icono + texto + color) y al menos una acción útil para continuar o reintentar.
- **SC-005**: Al recorrer la consulta por categoría, el buscador de residuos y el acceso contextual con lector de pantalla activo y texto ampliado al 200% en un teléfono móvil de pantalla pequeña, el 100% de los controles, listados y advertencias resulta enfocable y legible sin superposiciones ni textos truncados.

## Assumptions

- La guía de clasificación de residuos y sus reglas corresponden a lineamientos oficiales municipales vigentes en Loja alimentados externamente en modo de solo lectura para la consulta ciudadana.
- Se adopta un umbral de vigencia de **90 días** desde la última fecha de actualización para considerar vigente un registro de guía o clasificación (consistente con el catálogo institucional de barrios en `001`), dado que las reglas de clasificación cambian con menor frecuencia que las rutas u horarios operativos; superado ese plazo, la información continúa visible acompañada de la advertencia explícita de dato vencido.
- Se mantiene la expectativa de respuesta de la aplicación: resultados visibles en ≤ 3 segundos con conexión móvil normal y límite máximo de 10 segundos antes de finalizar la espera con error accionable o respaldo en caché.
- Las búsquedas responden únicamente a nombres oficiales y palabras clave registradas en la fuente institucional; no se utilizan modelos predictivos externos ni inferencias no respaldadas para asignar residuos desconocidos.
