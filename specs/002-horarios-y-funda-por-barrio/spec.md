# Feature Specification: Consulta de horarios y tipo de funda por barrio

**Feature Branch**: `002-horarios-y-funda-por-barrio`
**Created**: 2026-11-26
**Status**: Draft
**Input**: User description: "002-horarios-y-funda-por-barrio Consulta de días de recolección, ventanas horarias estimadas y color o tipo de funda correspondiente según el barrio seleccionado manualmente en EcoRuta Loja. La persona usuaria debe ver claramente qué funda sacar y en qué horario estimado pasa el camión recolector en su barrio, diferenciando estimaciones de horarios confirmados, mostrando fuente oficial y fecha de actualización, advirtiendo datos guardados sin conexión (caché), datos vencidos o faltantes sin extrapolar calendarios de otros barrios, y con acceso accesible en español de Loja para pantallas móviles."

## Clarifications

### Session 2026-11-26

- Q: ¿Dónde se muestran los horarios y el tipo de funda respecto a la vista de barrio de `001`? → A: Directamente dentro de la pantalla principal del barrio activo en un único desplazamiento vertical, sin pantallas intermedias ni barra de pestañas adicional.
- Q: ¿Qué ocurre con "Próxima recolección" si la ventana estimada de hoy ya terminó? → A: Si la hora estimada de fin de hoy ya pasó, "Próxima recolección" avanza al siguiente turno futuro y el turno de hoy se marca como "Ventana estimada concluida hoy"; si el turno de hoy no tiene hora estimada, se mantiene "Hoy" todo el día.
- Q: ¿Cómo se muestran los calendarios o turnos cuando falta algún dato (funda, hora, fuente o fecha)? → A: Se muestran los turnos válidos marcando explícitamente cada campo ausente ("Horario estimado no disponible" / "Funda pendiente de confirmación") y se muestra el aviso global "Información incompleta o sin confirmar" si falta fuente, fecha o algún dato esencial.
- Q: ¿Cómo se manejan los tipos y colores de funda en cada turno? → A: Se muestra siempre el nombre oficial publicado en el registro municipal asociado a un icono y color de apoyo conocido, usando un icono neutro de respaldo si aparece un tipo o color nuevo.
- Q: ¿Cuál es el umbral de vigencia de un calendario de horarios y cómo se muestra si vence? → A: 30 días desde su última actualización; sigue mostrando "Próxima recolección" y el calendario semanal con una advertencia visible de dato vencido ("Información vencida: puede haber cambiado").

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Consulta inmediata de próxima recolección y funda correspondiente (Priority: P1)

Una persona en Loja que ya eligió su barrio abre EcoRuta Loja antes de sacar sus residuos para saber rápidamente qué funda debe usar y en qué horario estimado pasará el camión recolector. En la vista de su barrio activo ve de un vistazo la próxima recolección (indicando si corresponde hoy o el próximo día programado), el color y nombre del tipo de funda, la ventana horaria presentada explícitamente como una **estimación referencial** (no como garantía), la fuente oficial del Municipio de Loja y la fecha de última actualización, todo legible en pantalla móvil y comprensible mediante lector de pantalla sin depender únicamente del color.

**Why this priority**: Responder "¿qué funda saco hoy y a qué hora aproximada pasa el camión?" es la razón principal por la que la ciudadanía abre EcoRuta Loja a diario.

**Independent Test**: Con un barrio activo que cuente con calendario municipal confirmado, abrir la pantalla del barrio y verificar que muestre la próxima recolección, el nombre/color/icono de la funda correspondiente, la etiqueta explícita de ventana horaria estimada con su nota de limitación, la fuente oficial y la fecha de actualización, navegando completamente con lector de pantalla.

**Acceptance Scenarios**:

1. **Given** una persona usuaria con un barrio activo que tiene horario y funda registrados, **When** accede a la consulta de su barrio, **Then** visualiza un resumen destacado con el próximo día de recolección, la ventana horaria marcada explícitamente como estimación y el tipo/color de funda expresado mediante texto, icono y color de apoyo.
2. **Given** un calendario con ventana horaria registrada, **When** la persona lee la información de llegada del camión recolector, **Then** la interfaz diferencia claramente los datos confirmados por el municipio (días y tipo de funda) de las horas estimadas de paso e incluye una explicación breve de que los horarios pueden variar por tráfico, clima u operación municipal.
3. **Given** una persona que utiliza lector de pantalla o tiene dificultad para distinguir colores, **When** consulta la funda que corresponde sacar, **Then** recibe el nombre completo del tipo y color de funda acompañado de un icono o símbolo distintivo sin depender únicamente del color.

---

### User Story 2 - Calendario semanal completo y cambio limpio entre barrios (Priority: P1)

Además de ver la próxima recolección, la persona usuaria necesita revisar todos los días de la semana en que pasa el camión recolector por su barrio (por ejemplo, si hay recolección diferenciada con fundas distintas según el día). Si cambia a otro barrio desde la selección manual, la consulta de horarios y fundas se actualiza estrictamente para el nuevo barrio y nunca mezcla ni hereda horarios del barrio anterior.

**Why this priority**: En la recolección diferenciada semanal cambia el tipo de funda según el día; además, al cambiar de barrio es crítico evitar mostrar por error el calendario del sector anterior.

**Independent Test**: Consultar un barrio con múltiples días y diferentes fundas en la semana verificando el calendario semanal completo; luego cambiar a otro barrio y verificar que los días, horarios estimados y fundas correspondan exclusivamente al nuevo barrio (o muestren ausencia de datos si el nuevo barrio no tiene calendario registrado).

**Acceptance Scenarios**:

1. **Given** un barrio con más de un turno semanal o distintos tipos de funda según el día, **When** la persona revisa el calendario de su barrio, **Then** visualiza ordenadamente todos los días de recolección de la semana, cada uno con su ventana horaria estimada y su tipo/color de funda correspondiente.
2. **Given** que la persona estaba consultando los horarios del barrio A y cambia manualmente al barrio B, **When** vuelve a la vista del barrio activo, **Then** todos los horarios, fundas, fuente y fecha se actualizan exclusivamente para el barrio B sin conservar restos del barrio A.
3. **Given** un barrio A con calendario completo y un barrio B sin calendario confirmado, **When** la persona cambia del barrio A al barrio B, **Then** el sistema indica que el barrio B no cuenta con calendario registrado en lugar de mostrar o reutilizar el del barrio A.

---

### User Story 3 - Trazabilidad sin conexión, datos vencidos, incompletos o faltantes (Priority: P2)

Cuando la persona consulta los horarios de su barrio sin conexión a internet, con fallos temporales de carga, o cuando el registro del barrio seleccionado está vencido, pendiente de confirmación municipal, incompleto (por ejemplo, sin hora estimada o sin funda asignada) o simplemente aún no tiene calendario publicado, la aplicación comunica exactamente la situación real con su fuente y fecha originales, ofrece acciones útiles para continuar y nunca inventa horarios ni copia el calendario de otro barrio.

**Why this priority**: Mostrar un horario o una funda inventada o desactualizada provoca que la ciudadanía saque la basura el día equivocado o con la funda incorrecta, destruyendo la confianza en el servicio.

**Independent Test**: Probar la consulta del barrio activo en modo sin conexión con y sin datos guardados, con error de carga o espera agotada, con un calendario vencido (>30 días desde su última actualización), con un registro marcado como no confirmado, con un turno sin ventana horaria o sin tipo de funda, y con un barrio sin calendario publicado; verificando mensajes claros en español de Loja, indicadores visuales con icono + texto y acciones útiles en cada caso.

**Acceptance Scenarios**:

1. **Given** que el dispositivo está sin conexión pero existe una copia guardada (caché) del calendario del barrio activo, **When** la persona consulta los horarios, **Then** muestra el calendario guardado junto con un indicador visible persistente `"Datos guardados sin conexión"` (icono + texto), la fuente oficial, la fecha de actualización original del calendario y una acción para reintentar actualizarlo.
2. **Given** que el dispositivo está sin conexión y no existe copia guardada del calendario ni conexión al servicio, **When** la persona intenta consultar su barrio, **Then** muestra un estado claro de falta de conexión con un botón para reintentar, sin inventar días, horas ni fundas de ejemplo.
3. **Given** que un calendario tiene fecha de actualización vencida o estado no confirmado por el Municipio de Loja, **When** la persona lo visualiza, **Then** aparece una advertencia visible (icono + texto + color de apoyo) explicando que la información está vencida o pendiente de confirmación municipal y requiere precaución.
4. **Given** que el barrio seleccionado no tiene calendario publicado o que un turno carece de ventana horaria estimada o de tipo de funda, **When** la persona consulta su barrio, **Then** informa claramente qué dato falta o que aún no hay calendario registrado para ese barrio, ofreciendo reintentar o cambiar de barrio, sin extrapolar horarios de barrios vecinos ni completar valores faltantes.
5. **Given** que la carga del calendario tarda o falla temporalmente, **When** la persona abre la vista del barrio, **Then** muestra primero un estado de carga accesible y, ante fallo o espera agotada, ofrece reintentar o consultar la copia guardada en caché si está disponible.

---

### Edge Cases

- **Sin barrio seleccionado o barrio ya no vigente**: Si la persona intenta acceder a horarios y fundas sin haber elegido un barrio o si su barrio dejó de estar vigente, esta funcionalidad no debe mostrar calendarios de ejemplo ni de otro sector; debe remitir a la selección de barrio.
- **Múltiples turnos en un mismo día**: Si un barrio tiene recolección diferenciada con más de un turno o funda en el mismo día (por ejemplo, mañana orgánica y tarde reciclable), ambos turnos deben mostrarse de forma clara y diferenciada por horario estimado y tipo de funda.
- **Horario confirmado frente a ventana estimada**: Si la fuente oficial solo define el día y la funda pero no una hora estimada, el sistema debe mostrar el día y la funda indicando explícitamente `"Horario estimado no disponible"` en lugar de inventar una franja horaria.
- **Datos de barrio vigentes pero calendario vencido**: Si el nombre del barrio está vigente pero su calendario de recolección supera el umbral de vigencia, la advertencia de vencimiento debe reflejarse específicamente sobre el calendario sin ocultar la fecha real de actualización.
- **Cambio de hora del dispositivo o zona horaria**: El cálculo de `"hoy"` o `"próxima recolección"` debe evaluarse en la hora local de Loja (Ecuador) y nunca debe sobrescribir la fecha de actualización del calendario con la fecha actual del teléfono.
- **Pantallas pequeñas y texto ampliado**: Con tamaños de fuente del sistema ampliados por accesibilidad, las tarjetas de próxima recolección, nombre de funda, horas estimadas, advertencias y botones deben permanecer legibles sin superposiciones ni cortes de texto.

## Requirements *(mandatory)*

### Functional Requirements

#### Consulta de horarios y tipo de funda por barrio

- **FR-001**: El sistema DEBE mostrar directamente dentro de la pantalla principal del barrio activo los días de recolección, las ventanas horarias y el tipo/color de funda correspondientes únicamente al barrio seleccionado manualmente por la persona usuaria, sin exigir cuenta, inicio de sesión, permiso de ubicación ni navegación adicional al abrir la aplicación.
- **FR-002**: El sistema DEBE destacar claramente la próxima recolección (indicando si corresponde a `"Hoy"`, `"Mañana"` o el siguiente día programado según el día y hora local de Loja) junto con la funda correspondiente y la ventana horaria estimada. Si un turno de hoy posee hora estimada de fin y esta ya transcurrió, `"Próxima recolección"` DEBE avanzar al siguiente turno futuro y el turno de hoy DEBE mostrarse en el calendario semanal con la indicación `"Ventana estimada concluida hoy"`; si el turno de hoy no tiene hora estimada publicada, debe mantenerse como `"Hoy"` durante todo el día.
- **FR-003**: El sistema DEBE mostrar la programación semanal completa de recolección del barrio activo, ordenada cronológicamente por día y turno, permitiendo distinguir cuando existan varios turnos o fundas distintas en la semana.
- **FR-004**: Cuando la persona cambie su barrio activo, el sistema DEBE actualizar de inmediato los horarios y fundas al nuevo barrio y NO DEBE mostrar, conservar ni mezclar calendarios del barrio anterior.

#### Diferenciación de estimaciones, trazabilidad y no extrapolación

- **FR-005**: Toda ventana horaria de llegada o paso del camión recolector DEBE presentarse explícitamente como una **estimación** (por ejemplo, `"Horario estimado"` o `"Ventana referencial"`), diferenciada de los datos municipales confirmados (días y tipo de funda) y acompañada de una explicación breve de que puede variar por factores operativos.
- **FR-006**: Toda pantalla o tarjeta de horarios y fundas DEBE mostrar de forma visible la fuente oficial que respalda el calendario y la fecha de última actualización de esos datos.
- **FR-007**: El sistema DEBE distinguir de forma explícita y comprensible entre:
  - calendario municipal confirmado y vigente (con ventanas horarias tratadas como estimaciones),
  - datos guardados localmente sin conexión (caché),
  - calendario vencido, incompleto o pendiente de confirmación municipal.
- **FR-008**: Cuando los horarios mostrados provengan de la copia guardada sin conexión (caché), la interfaz DEBE indicarlo de forma persistente (`"Datos guardados sin conexión"`) conservando la fuente y fecha de actualización original del calendario, nunca la fecha actual del dispositivo.
- **FR-009**: Cuando el calendario de un barrio supere el umbral de vigencia de 30 días desde su última actualización o tenga estado no confirmado o campos incompletos, el sistema DEBE advertirlo explícitamente (`"Información vencida: puede haber cambiado"`, `"Pendiente de confirmación municipal"` o `"Información incompleta o sin confirmar"` si falta fuente oficial, fecha de actualización o algún dato esencial) y NO DEBE inventar horas, días ni tipos de funda faltantes. Si el calendario está vencido pero tiene turnos válidos, `"Próxima recolección"` y el calendario semanal DEBEN seguir mostrándose junto con la advertencia visible de vencimiento. Los turnos válidos que permanezcan disponibles DEBEN seguir mostrándose marcando únicamente cada campo ausente (`"Horario estimado no disponible"` o `"Funda pendiente de confirmación"`).
- **FR-010**: El sistema tiene estrictamente PROHIBIDO asumir o extrapolar que el calendario, horario o funda de un barrio aplica a otro barrio distinto; si un barrio carece de calendario registrado, debe mostrarse como sin calendario publicado.
- **FR-011**: Esta funcionalidad NO DEBE mostrar horarios ni fundas de simulación, demostración o ejemplo como si fueran cobertura real del Municipio de Loja.

#### Estados de interfaz, accesibilidad e idioma

- **FR-012**: El sistema DEBE contemplar y comunicar en español natural de Loja, con al menos una acción útil para continuar (reintentar o cambiar de barrio), los siguientes estados:
  1. Cargando calendario del barrio,
  2. Error de consulta o tiempo de espera agotado (límite máximo de 10 segundos antes de finalizar la espera y pasar a error o caché),
  3. Sin conexión con copia en caché disponible,
  4. Sin conexión y sin copia en caché disponible,
  5. Barrio sin calendario publicado o con datos faltantes/incompletos,
  6. Calendario vencido o no confirmado.
- **FR-013**: Todo indicador de tipo/color de funda y todo estado del calendario (vigente, en caché, vencido, no confirmado, incompleto, error) DEBE combinar color con texto descriptivo e icono o símbolo visible, sin depender nunca del color como único portador de significado. Cada turno DEBE mostrar el nombre oficial de la funda proveniente del registro municipal asociado a un icono y color de apoyo conocido (o un icono neutro accesible si surge un tipo de funda no catalogado previamente).
- **FR-014**: Toda la vista de horarios y fundas DEBE estar diseñada para teléfonos móviles (pantalla pequeña, desplazamiento vertical fluido en una columna y controles táctiles cómodos) y ser completamente operable con lector de pantalla, anunciando en orden lógico el barrio, la funda, el carácter estimado del horario, los avisos de estado y las acciones disponibles.

#### Alcance, exclusiones y fuentes de datos

- **FR-015**: **Alcance incluido**: Consulta de próxima recolección, calendario semanal, ventanas horarias estimadas, color y nombre de funda por barrio activo, trazabilidad oficial, uso de copia guardada sin conexión y manejo de estados de excepción.
- **FR-016**: **Exclusiones explícitas de esta especificación**: No incluye selección o búsqueda manual de barrios (`001-seleccion-barrio-y-base-datos`, ya existente y reutilizada), guía detallada de clasificación de qué residuo específico va en cada funda (`003-guia-clasificacion-residuos`), configuración de recordatorios locales (`004-recordatorios-locales`), seguimiento o simulación del camión recolector (`005-estado-recorrido-y-simulacion`), ni alertas enviadas al teléfono.
- **FR-017**: **Fuentes de datos declaradas**: Los calendarios de recolección y tipos de funda por barrio provienen exclusivamente de registros institucionales del Municipio de Loja consultados de forma remota con respaldo automático en caché local para lectura sin conexión, vinculados al identificador del barrio elegido localmente en `001`; no se utilizan fuentes de simulación ni datos personales en esta funcionalidad.

### Key Entities *(include if feature involves data)*

- **Calendario de Recolección por Barrio (`HorarioBarrio`)**: Representa la programación oficial asociada a un único identificador de barrio de Loja (`barrioId`). Atributos esenciales: identificador de barrio vinculado, lista de turnos programados, fuente oficial del Municipio de Loja, fecha de última actualización, estado de confirmación municipal (`confirmado`, `no confirmado`) y estado de vigencia frente al umbral definido.
- **Turno de Recolección (`TurnoRecoleccion`)**: Representa cada frecuencia semanal dentro de un calendario. Atributos esenciales: día de la semana, hora de inicio y fin estimadas (opcionales si el municipio no las publica, siempre tratadas como estimación), tipo/color oficial de funda (opcional si está pendiente de confirmación; combina clave visual opcional con el nombre oficial publicado en el registro municipal), y nota opcional de aclaración operativa.
- **Resumen de Próxima Recolección (`ProximaRecoleccion`)**: Derivación calculada localmente a partir del calendario del barrio y la fecha/hora actual de Loja para destacar si la recolección aplica hoy, mañana o el próximo día disponible, preservando el carácter estimado del horario y la fiabilidad del registro.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 100% de las personas usuarias de prueba con un barrio ya seleccionado identifica en menos de 15 segundos qué tipo/color de funda corresponde sacar y la ventana horaria estimada de su próxima recolección.
- **SC-002**: El 100% de las pantallas de horarios distingue explícitamente las ventanas horarias como estimaciones (con texto aclaratorio), muestra la fuente oficial y la fecha de actualización del calendario, y expresa cada tipo de funda con texto e icono además de color.
- **SC-003**: En pruebas de cambio de barrio hacia uno distinto o hacia uno sin calendario, el 100% de los casos actualiza o limpia la vista sin mostrar ni reutilizar horarios ni fundas de otros barrios.
- **SC-004**: En pruebas sin conexión (con y sin caché), de error de carga o espera agotada (≤ 10 s), de calendario vencido, de datos no confirmados y de barrio sin calendario, el 100% de los escenarios muestra un mensaje claro en español de Loja, indicadores no dependientes solo del color y una acción útil para continuar o reintentar.
- **SC-005**: Al recorrer la consulta de horarios y fundas con lector de pantalla activo y texto ampliado al 200% en un dispositivo móvil, el 100% de la información clave (próxima recolección, funda, estimación, fuente, fecha y avisos) resulta legible y enfocable sin textos superpuestos ni recortados.

## Assumptions

- Esta funcionalidad se apoya directamente en el barrio activo elegido mediante `001-seleccion-barrio-y-base-datos`; si la persona aún no ha seleccionado un barrio, se reutiliza el flujo de selección de `001`.
- Se adopta un umbral de vigencia de **30 días** desde la última fecha de actualización para los calendarios de recolección (más estricto que los 90 días del catálogo de barrios porque los horarios y rutas municipales pueden ajustarse con mayor frecuencia); pasado ese plazo, tanto el resumen de `"Próxima recolección"` como el calendario siguen visibles con una advertencia de vencimiento.
- Para la carga del calendario del barrio activo se mantiene la expectativa de respuesta de `001`: visualización en ≤ 3 segundos con conexión móvil normal y límite máximo de 10 segundos antes de pasar a error o respaldo en caché.
- El detalle de qué residuos concretos pertenecen a cada tipo de funda (por ejemplo, restos de comida, plásticos o envases) corresponde a la especificación `003-guia-clasificacion-residuos`; en `002` basta identificar con claridad el nombre y color oficial de la funda correspondiente a cada turno.
