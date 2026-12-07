# Feature Specification: Selección manual de barrio de Loja y base de consulta ciudadana con trazabilidad de datos

**Feature Branch**: `001-seleccion-barrio-y-base-datos`
**Created**: 2026-11-13
**Status**: Draft
**Input**: User description: "001-seleccion-barrio-y-base-datos Selección manual de barrio de Loja y base de consulta ciudadana con trazabilidad de datos para EcoRuta Loja. La persona usuaria debe poder buscar y seleccionar su barrio manualmente desde una lista de barrios con cobertura municipal registrada, sin crear cuenta, sin iniciar sesión y sin que el permiso de ubicación sea obligatorio. El barrio seleccionado debe recordarse localmente en el dispositivo entre sesiones y poder cambiarse en cualquier momento. Toda información de barrios mostrada debe indicar su fuente oficial y fecha de última actualización, distinguir claramente cuando se muestran datos guardados sin conexión (caché), y contemplar estados claros de carga, error, sin conexión, barrio no encontrado o datos vencidos/no confirmados sin inventar información. La experiencia debe estar en español local de Loja, diseñada para pantallas móviles y accesible con lector de pantalla."

## Clarifications

### Session 2026-11-26

- Q: ¿Tras cuántos días desde la última actualización se considera vencido un registro de barrio? → A: 90 días.
- Q: ¿Qué ocurre si el barrio guardado ya no figura en el catálogo vigente? → A: Se conserva la preferencia, se muestra aviso de "barrio ya no vigente" sin sus datos y se pide elegir otro barrio.
- Q: ¿Es obligatorio elegir un barrio en el primer uso? → A: El primer uso abre directamente la selección de barrio; las funciones que dependen del barrio se habilitan solo después de elegirlo.
- Q: ¿Cuál es el tiempo objetivo de carga del catálogo y cuándo se considera fallida la espera? → A: Lista visible en ≤ 3 s con conexión normal; tras 10 s sin respuesta se muestra error o datos guardados.
- Q: ¿En qué campos busca el buscador de barrios? → A: Nombre oficial, parroquia/sector de referencia y nombres alternativos registrados en la fuente oficial.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Búsqueda y selección manual de barrio sin registro ni ubicación (Priority: P1)

Una persona que vive o permanece en Loja abre EcoRuta Loja en su teléfono para ubicar su barrio y dejarlo configurado como su punto de consulta habitual. Puede acceder de inmediato a la pantalla de selección sin crear una cuenta, sin iniciar sesión y sin conceder permisos de ubicación del dispositivo. Desde allí explora la lista de barrios con cobertura municipal registrada o escribe el nombre de su barrio en un buscador tolerante a mayúsculas y tildes, elige su barrio y visualiza la ficha básica confirmada con la fuente oficial del Municipio de Loja y la fecha de última actualización.

**Why this priority**: Es la puerta de entrada indispensable de toda la aplicación. Sin un barrio seleccionado manualmente de forma rápida, privada y con respaldo verificable, ninguna consulta posterior de horarios, fundas o recordatorios puede operar.

**Independent Test**: Se puede probar abriendo la aplicación en una instalación limpia sin permisos de ubicación ni credenciales, buscando un barrio existente (con y sin tildes), seleccionándolo y verificando que se muestre la confirmación del barrio junto con su fuente oficial y fecha de actualización, incluso navegando exclusivamente con lector de pantalla.

**Acceptance Scenarios**:

1. **Given** una persona usuaria que abre la aplicación por primera vez con permisos de ubicación desactivados y sin cuenta de usuario, **When** accede a la aplicación, **Then** se abre directamente la pantalla de selección de barrio, donde puede ver y buscar en la lista de barrios registrados sin bloqueos de registro ni solicitudes obligatorias de ubicación.
2. **Given** la lista de barrios disponibles con cobertura municipal registrada, **When** la persona escribe parte del nombre de su barrio (por ejemplo, `"san sebastian"` para encontrar `"San Sebastián"`), **Then** la lista se filtra en español mostrando únicamente las coincidencias relevantes junto con su estado de información.
3. **Given** un resultado coincidente en la lista, **When** la persona toca o activa el barrio con lector de pantalla, **Then** queda establecido como su barrio activo y se muestra claramente su nombre, parroquia o sector de referencia (si está confirmado), la fuente oficial municipal y la fecha de última actualización.

---

### User Story 2 - Persistencia local entre sesiones y cambio de barrio (Priority: P1)

Una vez que la persona usuaria eligió su barrio, espera que EcoRuta Loja lo recuerde automáticamente cada vez que vuelva a abrir la aplicación en su teléfono, sin tener que buscarlo de nuevo. Además, si se muda, apoya a un familiar o desea consultar otro sector de Loja, puede cambiar de barrio en cualquier momento mediante una acción clara y directa.

**Why this priority**: La consulta ciudadana sobre recolección es recurrente; obligar a elegir el barrio en cada apertura frustraría el uso cotidiano y reduciría la retención.

**Independent Test**: Se puede probar seleccionando un barrio, cerrando por completo la aplicación, volviendo a abrirla para verificar que mantiene el barrio elegido, y luego ejecutando la acción de cambio de barrio para seleccionar otro distinto y comprobar que la nueva elección persiste tras otro reinicio.

**Acceptance Scenarios**:

1. **Given** que la persona usuaria ya seleccionó un barrio en una sesión anterior, **When** cierra la aplicación y la vuelve a abrir, **Then** la aplicación recuerda localmente ese barrio y lo muestra como barrio activo desde el inicio sin pedir volver a buscarlo.
2. **Given** que la persona visualiza su barrio activo, **When** selecciona la opción para cambiar de barrio y elige uno nuevo de la lista, **Then** el barrio activo se actualiza de inmediato, refleja su propia fuente oficial y fecha de actualización, y el cambio queda guardado para sesiones futuras.
3. **Given** que el barrio guardado anteriormente dejó de existir o fue retirado del catálogo vigente, **When** la aplicación carga el catálogo actualizado, **Then** conserva la preferencia guardada sin borrarla automáticamente, muestra un aviso visible de "Barrio ya no vigente" sin presentar los datos anteriores de ese barrio y solicita elegir un barrio del catálogo actualizado; la preferencia solo se reemplaza cuando la persona selecciona un nuevo barrio.

---

### User Story 3 - Trazabilidad, consulta sin conexión y estados de excepción claros (Priority: P2)

Cuando la persona usuaria consulta su barrio o explora la lista bajo conectividad inestable, ausencia total de internet, fallos de carga, registros desactualizados o búsquedas de barrios aún no incluidos en el catálogo municipal, la aplicación informa con honestidad la situación real. Si existe una copia guardada localmente (caché), permite consultarla advirtiendo que corresponde a datos guardados sin conexión y mostrando la fecha de la última actualización conocida; si faltan datos o están vencidos, lo advierte explícitamente y ofrece acciones útiles para continuar.

**Why this priority**: La confianza pública en EcoRuta Loja depende de nunca disfrazar datos antiguos, ausentes o sin conexión como confirmaciones vigentes en tiempo real.

**Independent Test**: Se puede probar simulando pérdida de red con y sin datos guardados previamente, provocando un error de carga, buscando un término inexistente (p. ej., `"Barrio Inexistente"`) y cargando un registro con fecha vencida o estado no confirmado; verificando que cada estado muestre un mensaje claro en español lojano con icono + texto (no solo color) y una acción útil para continuar.

**Acceptance Scenarios**:

1. **Given** que el dispositivo está sin conexión pero ya consultó el catálogo de barrios en una sesión previa, **When** la persona abre la aplicación o consulta su barrio, **Then** visualiza los datos guardados junto con un indicador visible que combina texto e icono señalando `"Datos guardados sin conexión"`, su fuente oficial y fecha de última actualización, además de una opción para reintentar la actualización cuando recupere conexión.
2. **Given** que el dispositivo está sin conexión y nunca ha descargado datos ni tiene barrio guardado, **When** la persona abre la aplicación, **Then** se muestra un estado claro de falta de conexión explicando que no hay datos guardados aún y ofreciendo un botón de reintentar sin mostrar barrios ficticios ni de ejemplo.
3. **Given** que existe un problema temporal al consultar el catálogo municipal o que la carga está en progreso, **When** la aplicación intenta obtener la lista de barrios, **Then** comunica primero un estado de carga accesible y, ante error, muestra un mensaje directo en español con una acción clara para reintentar (y acceso a la copia guardada si existe).
4. **Given** que un registro de barrio tiene datos vencidos o marcados como no confirmados por el municipio, **When** la persona lo visualiza, **Then** se muestra una advertencia visible (con icono y texto, no solo color) indicando que la información está vencida o pendiente de confirmación y sin completar ni inventar los campos faltantes.
5. **Given** que la persona busca el nombre de un barrio que no existe o no tiene cobertura municipal registrada en la lista, **When** consulta los resultados de búsqueda, **Then** se indica claramente que ese barrio no se encuentra en el registro de cobertura disponible, ofreciendo limpiar la búsqueda para ver todos los barrios registrados sin asumir cobertura ni redirigir automáticamente a otro barrio vecino.

---

### Edge Cases

- **Búsqueda con espacios adicionales, tildes o mayúsculas/minúsculas**: Escribir `"  jipiro "` o `"SAN SEBASTIAN"` debe encontrar `"Jipiro"` o `"San Sebastián"` respectivamente.
- **Búsqueda por parroquia o nombre alternativo**: Escribir el nombre de una parroquia/sector o un nombre alternativo registrado oficialmente debe listar los barrios correspondientes mostrando siempre su nombre oficial; un nombre popular no registrado en la fuente oficial no debe producir coincidencias.
- **Catálogo vacío**: Si el catálogo municipal publicado devuelve cero barrios válidos (sin error de red), la pantalla debe mostrar un estado informativo indicando que aún no hay barrios registrados disponibles y permitir reintentar, nunca llenar la lista con datos de demostración.
- **Registros incompletos en el catálogo**: Si un barrio carece de alguno de sus metadatos obligatorios de procedencia (fuente oficial o fecha de actualización), debe marcarse como `"Información incompleta o sin confirmar"` en lugar de mostrar una fecha falsa o la fecha actual del teléfono.
- **Cambio rápido de búsqueda o selección repetida**: Tocar múltiples veces el mismo barrio o cambiar rápidamente la consulta de búsqueda no debe provocar estados inconsistentes ni bloquear la interfaz.
- **Preferencia local corrupta o ilegible**: Si el identificador de barrio guardado localmente en el teléfono resulta inválido o ilegible, la aplicación debe descartarlo de forma segura y guiar suavemente a la pantalla de selección manual sin cerrarse inesperadamente.
- **Pantallas pequeñas y texto ampliado**: Con tamaños de fuente del sistema aumentados por accesibilidad, el nombre del barrio, las etiquetas de fuente/fecha/caché y los botones de acción deben permanecer legibles sin superponerse ni quedar recortados.

## Requirements *(mandatory)*

### Functional Requirements

#### Gestión y selección manual de barrio

- **FR-001**: El sistema DEBE permitir a cualquier persona buscar y seleccionar manualmente su barrio desde un catálogo de barrios con cobertura municipal registrada en Loja, sin exigir creación de cuenta, inicio de sesión ni autenticación previa.
- **FR-002**: El sistema DEBE operar plenamente sin solicitar ni requerir el permiso de ubicación del dispositivo para buscar, seleccionar, consultar o cambiar de barrio.
- **FR-002a**: Cuando no exista un barrio guardado (primer uso o preferencia ilegible), el sistema DEBE abrir directamente la pantalla de selección de barrio; las funciones que dependen del barrio DEBEN permanecer deshabilitadas, con una indicación clara de que requieren elegir barrio, hasta que la persona seleccione uno.
- **FR-003**: El buscador de barrios DEBE encontrar coincidencias parciales en el nombre oficial del barrio, en su parroquia o sector de referencia y en los nombres alternativos registrados en la fuente oficial, ignorando diferencias entre mayúsculas, minúsculas, tildes y espacios iniciales o finales. Cuando la coincidencia provenga de un nombre alternativo o de la parroquia/sector, el resultado DEBE mostrar el nombre oficial del barrio. El sistema NO DEBE generar nombres alternativos que no consten en la fuente oficial.
- **FR-004**: El sistema DEBE guardar localmente en el dispositivo el barrio seleccionado por la persona usuaria para recordarlo automáticamente entre cierres y reaperturas de la aplicación.
- **FR-005**: El sistema DEBE ofrecer en todo momento una acción visible y accesible para cambiar el barrio seleccionado por otro del catálogo vigente.
- **FR-005a**: Si el barrio guardado localmente ya no figura en el catálogo vigente, el sistema DEBE conservar la preferencia sin borrarla automáticamente, mostrar un aviso de "Barrio ya no vigente" sin presentar los datos anteriores de ese barrio y solicitar a la persona elegir otro barrio; la preferencia solo se reemplaza cuando la persona realiza una nueva selección.

#### Trazabilidad, frescura y distinción de origen de datos

- **FR-006**: Toda visualización de un barrio (en su ficha activa o detalle) DEBE mostrar explícitamente el nombre de la fuente oficial municipal que respalda el registro y la fecha de última actualización de esos datos.
- **FR-007**: El sistema DEBE distinguir de forma explícita y comprensible entre:
  - información municipal confirmada y vigente,
  - datos guardados localmente sin conexión (caché),
  - datos vencidos o pendientes de confirmación municipal.
- **FR-008**: Cuando los datos mostrados provengan de la copia guardada sin conexión (caché), la interfaz DEBE indicarlo de forma persistente (por ejemplo, `"Datos guardados sin conexión"`) conservando la fuente y fecha de actualización original del registro, nunca la fecha del día actual del teléfono.
- **FR-009**: Cuando la información de un barrio supere el umbral de vigencia de 90 días desde su fecha de última actualización o carezca de confirmación oficial completa, el sistema DEBE advertirlo claramente y tiene prohibido inventar, estimar silenciosamente o extrapolar datos de otros barrios para rellenar la información faltante.
- **FR-010**: Esta funcionalidad NO DEBE mostrar barrios de ejemplo, simulaciones ni demostraciones como si formaran parte de la cobertura municipal real; si no hay cobertura registrada para una búsqueda, debe informarse como no encontrada.

#### Estados de interfaz, privacidad, idioma y accesibilidad

- **FR-011**: El sistema DEBE contemplar y presentar mensajes claros en español natural de Loja, junto con una acción útil para continuar, en todos los siguientes estados:
  1. Cargando catálogo o barrio guardado,
  2. Error de consulta o servicio no disponible,
  3. Sin conexión con datos en caché disponibles,
  4. Sin conexión y sin datos en caché disponibles,
  5. Barrio no encontrado en la búsqueda o catálogo vacío,
  6. Datos vencidos o no confirmados.
- **FR-011a**: Con conexión normal, la lista de barrios DEBE mostrarse en un máximo de 3 segundos. Si tras 10 segundos no se obtiene respuesta, el sistema DEBE finalizar la espera y mostrar el estado de error con opción de reintentar o, si existen, los datos guardados sin conexión con su indicador correspondiente.
- **FR-012**: El sistema DEBE mantener las preferencias personales de selección de barrio exclusivamente en el dispositivo del usuario y NO DEBE recopilar, exigir ni almacenar dirección exacta, coordenadas GPS ni historial de ubicación.
- **FR-013**: Todos los indicadores de estado (vigente, guardado sin conexión, vencido/no confirmado, error) DEBEN combinar color con texto descriptivo e icono o símbolo visible, sin depender exclusivamente del color para comunicar significado.
- **FR-014**: Todas las pantallas, campos de búsqueda, elementos de lista, avisos de estado y acciones de selección o cambio DEBEN estar optimizados para uso móvil con una mano (controles táctiles cómodos y diseño adaptable a pantallas pequeñas) y ser completamente operables mediante lector de pantalla con etiquetas, roles y anuncios de estado claros.

#### Alcance, exclusiones y fuentes de datos

- **FR-015**: **Alcance incluido**: Consulta ciudadana del catálogo de barrios con cobertura registrada, búsqueda y selección manual, persistencia local del barrio activo, trazabilidad de fuente/fecha y manejo completo de estados de conexión, vigencia y error.
- **FR-016**: **Exclusiones explícitas de esta especificación**: No incluye consulta de horarios detallados ni tipo de funda (`002-horarios-y-funda-por-barrio`), guía de clasificación de residuos (`003-guia-clasificacion-residuos`), recordatorios locales (`004-recordatorios-locales`), estado o simulación del recorrido del camión (`005-estado-recorrido-y-simulacion`), detección automática por GPS ni cuentas de usuario.
- **FR-017**: **Fuentes de datos declaradas**: Los registros de barrios provienen exclusivamente del catálogo municipal institucional consultado de forma remota (con respaldo automático en caché local para lectura sin conexión), mientras que el barrio elegido por la persona reside únicamente en el almacenamiento local del dispositivo; no se emplean fuentes de simulación en esta funcionalidad.

### Key Entities *(include if feature involves data)*

- **Barrio con Cobertura (`Barrio`)**: Representa un barrio o sector de la ciudad de Loja registrado en el catálogo municipal. Atributos esenciales: identificador único estable, nombre oficial en español, parroquia o referencia territorial (si está confirmada), nombres alternativos registrados en la fuente oficial (opcional, puede estar vacío), estado de cobertura/confirmación (`confirmado`, `no confirmado`), origen de la información (`fuente oficial`), fecha de última actualización (`actualizado el`) y estado de vigencia frente al umbral definido.
- **Selección Local de Barrio (`PreferenciaBarrioUsuario`)**: Representa la elección manual guardada en el dispositivo de la persona usuaria sin vinculación a una cuenta ni datos personales. Atributos esenciales: identificador del barrio elegido, nombre de respaldo para identificarlo si el catálogo aún está cargando o sin red, y marca temporal en que la persona realizó la selección en su teléfono.
- **Estado de Disponibilidad de Datos (`EstadoConsultaBarrio`)**: Representa el contexto verificable bajo el cual se presentan los datos al ciudadano (vigente en línea, guardado sin conexión/caché, vencido, no confirmado, cargando, error o sin cobertura encontrada), permitiendo que la interfaz comunique honestamente la fiabilidad de lo mostrado.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 100% de las personas usuarias de prueba puede buscar, seleccionar su barrio y visualizar la ficha confirmada con fuente y fecha en menos de 30 segundos desde la apertura inicial, sin crear cuenta ni conceder permisos de ubicación.
- **SC-002**: El 100% de los cierres y reaperturas de la aplicación conserva automáticamente el barrio seleccionado localmente y permite cambiarlo a otro barrio en 3 pasos o menos desde la vista principal.
- **SC-003**: El 100% de las vistas de barrio confirmadas o en caché muestra de forma visible la fuente oficial y la fecha de última actualización, sin presentar valores inventados ante campos faltantes o vencidos.
- **SC-004**: En pruebas sin conexión, de error de carga, de datos vencidos/no confirmados y de búsqueda sin coincidencias, el 100% de los escenarios muestra un mensaje comprensible en español de Loja, un indicador visual que no depende solo del color y al menos una acción útil para continuar o reintentar.
- **SC-005**: Al recorrer el flujo completo de búsqueda, selección, consulta y cambio de barrio con lector de pantalla activo y con tamaño de texto ampliado en un dispositivo móvil, el 100% de los controles interactivos y estados críticos resulta comprensible, enfocable y operable sin bloqueos ni textos truncados ilegibles.
- **SC-006**: En al menos el 95% de las aperturas con conexión móvil normal, la lista de barrios se muestra en 3 segundos o menos, y en el 100% de los casos sin respuesta la espera termina como máximo a los 10 segundos con un estado de error accionable o con los datos guardados identificados como tales.

## Assumptions

- El catálogo inicial de barrios de Loja con cobertura municipal se alimenta y mantiene externamente desde una fuente institucional verificada antes de ser consultado por la aplicación ciudadana; la aplicación actúa en modo de solo lectura sobre ese catálogo.
- Se adopta un umbral de vigencia de **90 días** desde la última fecha de actualización (`actualizado el`) para considerar un registro de barrio como vigente cuando el municipio no especifique una fecha de expiración distinta; superado ese plazo, el registro sigue siendo visible pero se etiqueta explícitamente como dato vencido pendiente de verificación.
- El término local `"barrio"` en Loja puede incluir ocasionalmente el nombre de una parroquia urbana o sector de referencia para evitar ambigüedades entre barrios con nombres similares, siempre que dicho dato figure en la fuente oficial.
- Una persona que utilice la aplicación para varios hogares o familiares cubre su necesidad cambiando manualmente el barrio activo en cualquier momento, por lo que no se requiere soporte multicuenta ni lista múltiple de favoritos en esta primera especificación.
