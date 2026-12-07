# Feature Specification: Recordatorios locales configurables antes de la recolección

**Feature Branch**: `004-recordatorios-locales`
**Created**: 2026-12-03
**Status**: Draft
**Input**: User description: "Implementar la funcionalidad 004-recordatorios-locales (Alertas configurables locales antes de la recolección) para EcoRuta Loja. Permitir que una persona en Loja active, configure, pause, reinicie/reprograme y cancele recordatorios locales en su teléfono antes de los turnos de recolección de su barrio activo, partiendo de los datos de 001 y 002 con ventana horaria estimada referencial, elección de anticipación, persistencia exclusivamente local sin cuentas ni datos personales en la nube, reconciliación coherente ante cambios de barrio/anticipación/horarios, solicitud just-in-time de permisos con alternativa visual ante permiso denegado (incluyendo denegación permanente), respeto estricto de verificabilidad y estados de excepción (sin barrio activo, sin horarios programables, permiso denegado, sin recordatorios configurados, activos, pausados, caché/vencidos y error del dispositivo), sin simulaciones presentadas como notificaciones reales, UX móvil accesible en español de Loja y estrategia de verificación nativa real en Android/iOS."

## Clarifications

### Session 2026-12-03

- Q: ¿Cómo debe estructurarse la ubicación y navegación de los recordatorios en la interfaz? → A: Tarjeta resumen compacta en `"Tu barrio en Loja"` (junto a los horarios de `002`) que abre una pantalla dedicada `"Recordatorios locales"`, mostrando también acceso y estado claro cuando no hay barrio activo.
- Q: ¿El usuario configura los recordatorios para todo el barrio activo o por turno individual? → A: Configuración unificada por barrio: activar, pausar, reprogramar o cancelar aplica en conjunto a todos los turnos confirmados programables del barrio activo usando la misma anticipación.
- Q: ¿Cómo debe reaccionar el sistema cuando el usuario tenía recordatorios activos y cambia manualmente al Barrio B? → A: Cancelar de inmediato las alertas del Barrio A y reprogramar automáticamente para el Barrio B (con la misma anticipación) si tiene horarios programables confirmados y permiso vigente, mostrando un aviso claro de actualización (o detener la programación explicando la limitación si el Barrio B no es programable).
- Q: ¿Qué debe permitir el sistema cuando los horarios confirmados provienen de caché sin conexión o superan los 30 días de vigencia de `002`? → A: Permitir programar y mantener recordatorios basados en el último registro confirmado, mostrando siempre una advertencia persistente de caché sin conexión y/o dato vencido (`> 30 días`), fuente oficial, fecha original y botón para reintentar actualización en línea.
- Q: ¿Qué opciones de anticipación respecto a la hora de inicio estimada debe ofrecer el selector? → A: Cuatro opciones predefinidas: `15 minutos`, `30 minutos` (por defecto al configurar por primera vez), `1 hora` y `2 horas antes` de la hora de inicio estimada.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Activación y configuración de recordatorios locales desde el barrio activo (Priority: P1)

Una persona en Loja que ya eligió su barrio (`001`) y consulta sus días de recolección y tipo de funda (`002`) quiere recibir un aviso en su teléfono antes de que comience la ventana estimada del camión recolector, para alcanzar a preparar y sacar la funda correcta a tiempo. Desde la tarjeta resumen de recordatorios en `"Tu barrio en Loja"` (junto a sus horarios) abre la pantalla dedicada `"Recordatorios locales"`, elige con cuánta anticipación respecto a la hora de inicio estimada desea recibir la alerta, visualiza claramente qué ventana horaria estimada aplica y el recordatorio de que esa hora es referencial (nunca una garantía de paso del camión), y activa las alertas locales reales en su dispositivo sin crear cuenta, iniciar sesión ni activar el GPS.

**Why this priority**: Es la razón central de la funcionalidad: convertir la consulta pasiva de horarios y fundas en un aviso oportuno antes de cada turno de recolección sin depender de cuentas ni servicios remotos.

**Independent Test**: Con un barrio activo que posea al menos un turno municipal confirmado con ventana horaria estimada y tipo/color de funda, abrir la vista del barrio activo, seleccionar una anticipación (por ejemplo, 30 minutos antes), conceder el permiso solicitado en ese momento y verificar en un emulador o dispositivo móvil real que las alertas locales queden programadas en el sistema operativo para los turnos válidos, mostrando el próximo aviso calculado, la funda con icono + texto + color, la ventana estimada referencial, la fuente oficial y la fecha de actualización.

**Acceptance Scenarios**:

1. **Given** una persona usuaria con un barrio activo que tiene turnos confirmados con ventana horaria estimada y funda asignada, **When** visualiza la tarjeta resumen en `"Tu barrio en Loja"` y abre `"Recordatorios locales"` antes de configurarlos, **Then** visualiza el estado `"Sin recordatorios configurados"`, las opciones de anticipación respecto a la hora de inicio estimada, los turnos programables con su tipo/color de funda (icono + texto + color) y la nota explícita de que las horas son una estimación referencial y no garantizan la hora exacta de paso del camión.
2. **Given** la persona elige una anticipación y activa los recordatorios concediendo el permiso del sistema operativo, **When** el dispositivo confirma el registro de las alertas locales, **Then** tanto `"Recordatorios locales"` como la tarjeta resumen en `"Tu barrio en Loja"` reflejan el estado `"Recordatorios activos"`, muestran el próximo aviso programado en hora local de Loja junto con la funda correspondiente y conservan la preferencia únicamente en el almacenamiento local del teléfono entre cierres y reaperturas de la aplicación.
3. **Given** un barrio con múltiples turnos semanales confirmados o más de un turno con distinta funda en el mismo día, **When** la persona activa los recordatorios locales, **Then** se programa una alerta local diferenciada para cada turno programable con su funda, ventana horaria estimada y la anticipación seleccionada, sin duplicar alertas para una misma ocurrencia.

---

### User Story 2 - Permisos en el momento oportuno y alternativa visual ante permiso denegado (Priority: P1)

La persona usuaria instala y abre EcoRuta Loja por primera vez para revisar su barrio y horarios sin recibir solicitudes intrusivas de notificaciones al iniciar la aplicación. Únicamente cuando decide activar o reprogramar un recordatorio, la aplicación le explica en español cotidiano de Loja para qué necesita el permiso de notificaciones y solicita autorización al sistema operativo. Si la persona rechaza el permiso (incluso con denegación permanente en el sistema o revocación posterior desde ajustes), la aplicación lo informa con honestidad mediante icono, texto y color de apoyo, nunca afirma que haya alertas activas en segundo plano, muestra una alternativa visual útil dentro de la pantalla del barrio y ofrece acceso opcional a los ajustes del sistema por si decide habilitarlo más adelante.

**Why this priority**: Pedir permisos sin contexto genera desconfianza y rechazos; además, mentir diciendo que una alerta quedó programada cuando el permiso fue denegado rompe la confianza ciudadana y viola la privacidad y control del usuario.

**Independent Test**: Probar en instalación limpia de emulador o dispositivo móvil real que al abrir la app y navegar por barrios/horarios no se pida permiso de notificaciones; luego tocar activar recordatorios para verificar la explicación previa antes del diálogo del sistema, denegar una vez y denegar permanentemente, comprobando que la pantalla informe el estado denegado con icono + texto + color, no muestre el estado activo, presente la guía visual de hora sugerida de preparación dentro de la app y ofrezca abrir los ajustes del dispositivo.

**Acceptance Scenarios**:

1. **Given** una persona usuaria en instalación limpia sin permiso de notificaciones concedido, **When** abre la aplicación, elige un barrio y consulta sus horarios y guía de residuos, **Then** la aplicación NO solicita permiso de notificaciones automáticamente en ningún momento previo.
2. **Given** la persona toca activar o reprogramar recordatorios sin tener permiso concedido, **When** inicia la acción, **Then** primero visualiza una explicación clara en español de Loja indicando que las alertas se programan localmente en su teléfono sin cuentas ni ubicación y, al continuar, el sistema operativo presenta la solicitud de permiso.
3. **Given** que la persona deniega el permiso de notificaciones (de forma temporal o permanente) o lo revoca posteriormente desde los ajustes del teléfono, **When** vuelve a la vista de recordatorios, **Then** se muestra explícitamente el estado `"Permiso no concedido"` con icono, texto descriptivo y color de apoyo, nunca se indica que existan alertas programadas en segundo plano, se presenta dentro de la aplicación la hora visual recomendada para preparar y sacar la funda según la anticipación elegida, y se ofrece un acceso opcional para abrir los ajustes del sistema o reintentar.

---

### User Story 3 - Pausa, reinicio/reprogramación, cancelación reversible y reconciliación automática (Priority: P1)

Las rutinas en casa cambian: una persona puede salir de viaje, querer recibir el aviso con más tiempo, cambiar de barrio o recibir un ajuste municipal en los horarios de su sector. Desde la misma pantalla puede pausar temporalmente los recordatorios sin perder su anticipación elegida, reiniciarlos o reprogramarlos en un toque, o cancelarlos definitivamente de forma inmediata y reversible. Asimismo, si cambia de barrio activo, modifica la anticipación o cambian los horarios publicados del barrio, la aplicación actualiza o cancela de forma coherente las alertas programadas para nunca emitir avisos del barrio anterior ni de horarios desactualizados.

**Why this priority**: El control reversible y la sincronización coherente evitan que la persona reciba alertas molestas o equivocadas (por ejemplo, que le recuerden sacar funda verde en el horario de otro barrio).

**Independent Test**: Activar recordatorios para el Barrio A y verificar que existan alertas locales programadas; pausarlos y comprobar que se cancelan las alertas del sistema manteniendo la preferencia para reanudar; reprogramar/reanudar y cambiar la anticipación comprobando el nuevo horario programado; luego cambiar al Barrio B (uno con calendario válido y otro sin calendario confirmado) y simular actualización de horario del Barrio A, verificando que las alertas previas se cancelen y solo permanezcan programadas las que correspondan al estado vigente del barrio activo; finalmente cancelar definitivamente y comprobar el retorno al estado sin recordatorios configurados.

**Acceptance Scenarios**:

1. **Given** recordatorios activos para el barrio actual, **When** la persona selecciona `"Pausar recordatorios"`, **Then** las alertas pendientes se cancelan de inmediato en el sistema operativo, la pantalla cambia explícitamente al estado `"Recordatorios pausados"` conservando la anticipación elegida, y ofrece acciones claras para `"Reanudar"` (reprogramar) o `"Cancelar definitivamente"`.
2. **Given** recordatorios en estado `"Recordatorios pausados"`, **When** la persona selecciona `"Reanudar"` o `"Reprogramar"`, **Then** el sistema verifica el permiso vigente y los horarios programables del barrio activo, vuelve a programar las alertas reales en el sistema operativo y retorna al estado `"Recordatorios activos"`.
3. **Given** recordatorios activos o pausados, **When** la persona selecciona `"Cancelar recordatorios"`, **Then** se eliminan de inmediato todas las alertas locales pendientes del dispositivo, la configuración vuelve al estado `"Sin recordatorios configurados"` y puede volver a activarlos cuando lo desee.
4. **Given** recordatorios activos en el Barrio A y la persona cambia manualmente al Barrio B (o cambia la anticipación, o se actualizan los horarios del barrio activo), **When** se completa el cambio, **Then** todas las alertas del Barrio A o de la configuración anterior se cancelan de inmediato; si el estado resultante sigue activo, con permiso y con turnos confirmados programables, se reprograman coherentemente las alertas para el nuevo barrio/anticipación/horario mostrando un aviso claro de actualización; si el nuevo barrio no tiene horarios programables, la programación se detiene explicando la limitación.

---

### User Story 4 - Honestidad ante datos faltantes, no confirmados, en caché, vencidos o errores del dispositivo (Priority: P2)

Cuando no hay barrio seleccionado, cuando el barrio carece de horarios publicados, cuando el barrio o su calendario figuran como pendientes de confirmación municipal o incompletos, o cuando algún turno no tiene ventana horaria estimada confirmada, EcoRuta Loja explica claramente por qué no se pueden programar alertas y se abstiene de inventar horas. Cuando el horario confirmado proviene de copia guardada sin conexión (caché) o supera el umbral de vigencia establecido en `002` (> 30 días), o si el dispositivo falla al programar o cancelar alertas locales, la interfaz comunica con honestidad la condición real mediante icono, texto y color, sin simular notificaciones ni ocultar fallos.

**Why this priority**: Una alerta programada sobre datos no confirmados o con una hora inventada hace que la ciudadanía saque los residuos a destiempo y destruye la credibilidad del sistema.

**Independent Test**: Probar los flujos de recordatorios bajo cada condición límite: (a) sin barrio activo o con barrio ya no vigente, (b) barrio sin horarios publicados, (c) horario o barrio en estado no confirmado o incompleto, (d) turno individual sin ventana horaria estimada, (e) horario confirmado en caché sin conexión o vencido (> 30 días), y (f) fallo simulado del sistema operativo al programar o cancelar; verificando que solo en datos confirmados (advirtiendo si están en caché o vencidos) se programen alertas reales y en todos los demás casos se explique la limitación o error con acción útil para continuar.

**Acceptance Scenarios**:

1. **Given** que no hay barrio activo seleccionado (o el barrio guardado dejó de estar vigente en `001`), **When** la persona consulta la sección o flujo de recordatorios, **Then** se muestra el estado `"Sin barrio activo"` explicando que debe elegir primero su barrio en Loja, con un acceso directo para seleccionarlo y cero alertas programadas.
2. **Given** un barrio activo sin calendario publicado, o con registro de barrio/horario en estado `no confirmado` o `incompleto`, o cuyos turnos no tienen ventana horaria estimada confirmada, **When** la persona consulta los recordatorios, **Then** se muestra el estado `"Sin horarios programables"` explicando qué confirmación o dato falta (sin inventar horas por defecto ni extrapolar otro barrio), absteniéndose de programar alertas locales y cancelando cualquier alerta previa si ese barrio pasó a ese estado.
3. **Given** un barrio activo cuyo horario está confirmado y tiene ventana horaria estimada, pero los datos provienen de copia guardada sin conexión (`caché`) y/o superan el umbral vigente de `002` (> 30 días desde su actualización), **When** la persona consulta o programa recordatorios, **Then** la pantalla muestra una advertencia visible y persistente (icono + texto + color) indicando que la programación usa datos sin conexión y/o vencidos que pueden haber cambiado, conservando la fuente oficial y fecha original junto a una acción para reintentar actualizar cuando haya red.
4. **Given** que el dispositivo falla al intentar programar, reprogramar o cancelar alertas locales en el sistema operativo, **When** ocurre el error, **Then** se muestra el estado `"Error al programar o cancelar recordatorios"` con mensaje comprensible en español de Loja, icono + texto + color y botón para reintentar, sin afirmar nunca que la alerta quedó activa o cancelada si el dispositivo reportó fallo.

---

### Edge Cases

- **Anticipación que cruza la medianoche**: Si un turno confirmado inicia en la madrugada (por ejemplo, 01:00) y la persona elige 2 horas de anticipación, el aviso debe calcularse y programarse para las 23:00 del día anterior en hora local de Loja, aclarando explícitamente a qué turno y funda del día siguiente corresponde.
- **Hora de aviso de hoy ya transcurrida al momento de activar**: Si el turno de hoy comienza a las 08:00 y a las 07:45 la persona activa un recordatorio con 30 minutos de anticipación (el aviso de hoy habría sido a las 07:15), el sistema no debe emitir una alerta tardía falsa ni dar error; debe programar el siguiente aviso futuro válido (próximo turno de la semana o siguiente semana) e indicar claramente la fecha y hora exacta de esa próxima alerta.
- **Horario con mezcla de turnos completos e incompletos**: Si por evolución de datos un calendario confirmado contiene algún turno con ventana estimada confirmada y otro turno sin hora estimada, nunca debe inventarse una hora para el turno sin ventana; cualquier turno sin ventana horaria confirmada queda excluido de la programación y se informa explícitamente.
- **Múltiples turnos en el mismo día con distinta funda**: Si un barrio tiene dos turnos confirmados en un mismo día (por ejemplo, mañana orgánica y tarde reciclable), ambos deben generar alertas locales independientes con su identificador y mensaje propio de funda y ventana estimada, sin sobrescribirse entre sí.
- **Permiso revocado fuera de la aplicación**: Si la persona concedió permisos inicialmente pero luego desactiva las notificaciones para EcoRuta Loja desde los ajustes del sistema operativo, al regresar a la aplicación debe detectarse la pérdida de permiso, salir del estado `"Recordatorios activos"`, mostrar `"Permiso no concedido"` con la alternativa visual dentro de la app y ofrecer volver a ajustes o reintentar.
- **Barrio guardado retirado del catálogo (`Barrio ya no vigente`)**: Si el barrio que tenía recordatorios activos desaparece del catálogo vigente al actualizar datos en `001`, todas sus alertas programadas deben cancelarse de inmediato para evitar recordatorios de un sector no verificable.
- **Cambio rápido entre opciones de anticipación o toques repetidos en pausar/reanudar**: Tocar repetidamente los controles de pausa, reprogramación o anticipación debe resolverse secuencialmente de forma segura sin dejar alertas duplicadas ni estados contradictorios entre el sistema operativo y lo mostrado en pantalla.
- **Preferencias locales corruptas o ilegibles**: Si la configuración local de recordatorios resulta ilegible o inválida al iniciar, debe restablecerse de forma segura al estado `"Sin recordatorios configurados"` sin cerrar la aplicación inesperadamente ni dejar alertas activas huérfanas.
- **Pantallas pequeñas y texto ampliado al 200%**: En dispositivos con ancho reducido (`320×640`) y escala de texto al `200%`, las tarjetas de estado, selector de anticipación, detalle del próximo aviso, distintivo de funda, advertencias de estimación/caché/vencimiento y botones de pausa/reprogramación/cancelación deben mantenerse en una columna dentro de las zonas seguras de la pantalla sin desbordamientos, cortes ni áreas táctiles menores a `48×48 dp`.

## Requirements *(mandatory)*

### Functional Requirements

#### Creación, configuración y persistencia local de recordatorios

- **FR-001**: El sistema DEBE mostrar una tarjeta resumen compacta de estado en la vista del barrio activo (`"Tu barrio en Loja"`, junto a los horarios de `002`) que permita abrir la pantalla dedicada `"Recordatorios locales"`, además de ofrecer acceso y un estado informativo claro (`"Sin barrio activo"`, sin permitir activar alertas) cuando la persona aún no haya seleccionado un barrio en `001`.
- **FR-002**: El sistema DEBE construir las alertas programables de forma unificada para todo el barrio activo elegido manualmente en `001`, incluyendo en conjunto todos los turnos publicados de ese barrio en `002` que tengan día de recolección, tipo/color de funda y ventana horaria estimada confirmada (sin conmutadores individuales por turno; cualquier turno sin ventana confirmada queda excluido con aviso explícito); tiene prohibido asumir o extrapolar horarios de otros barrios.
- **FR-003**: El sistema DEBE permitir elegir con cuánta anticipación respecto a la hora de inicio estimada desea recibir la alerta entre exactamente cuatro opciones predefinidas (`15 minutos`, `30 minutos` —opción sugerida por defecto al configurar por primera vez—, `1 hora` y `2 horas antes`), calculando y mostrando de inmediato la fecha y hora exacta del próximo aviso en hora local de Loja junto con el recordatorio explícito de que la ventana horaria es una **estimación referencial**, nunca una garantía de paso del camión recolector.
- **FR-004**: Cuando el usuario active o reprograme recordatorios con permiso concedido, el sistema DEBE programar notificaciones locales reales en el sistema operativo del teléfono (Android e iOS) para las próximas ocurrencias de los turnos programables del barrio activo, indicando en el aviso el nombre del barrio, el tipo/color de funda correspondiente, la ventana horaria estimada y su carácter referencial.
- **FR-005**: El sistema DEBE guardar las preferencias y estado de los recordatorios (estado activo o pausado, anticipación elegida, barrio vinculado y referencias de programación) exclusivamente en el almacenamiento local del dispositivo, sin exigir cuentas, inicio de sesión ni escribir preferencias personales en servidores externos o en la nube.

#### Pausa, reinicio/reprogramación, cancelación y reconciliación coherente

- **FR-006**: Cuando los recordatorios estén configurados, el sistema DEBE permitir ejecutar de forma clara, inmediata y totalmente reversible las acciones de:
  1. Cambiar la anticipación seleccionada, reprogramando de inmediato las alertas activas en el sistema operativo.
  2. Pausar temporalmente los recordatorios, cancelando las alertas pendientes en el sistema operativo pero preservando localmente la anticipación elegida para reanudar sin reconfigurar.
  3. Reiniciar o reprogramar los recordatorios (tanto para reanudar desde pausa como para resincronizar alertas activas o recuperarse tras un error o habilitación de permiso).
  4. Cancelar definitivamente los recordatorios, eliminando todas las alertas programadas en el sistema operativo y regresando al estado `"Sin recordatorios configurados"`.
- **FR-007**: El sistema DEBE reconciliar coherentemente las alertas programadas en el sistema operativo ante cualquiera de los siguientes eventos:
  1. Cambio del barrio activo en `001` (o paso a barrio ya no vigente/no verificable): cancelar de inmediato todas las alertas del barrio anterior; si los recordatorios estaban activos, existe permiso y el nuevo barrio posee turnos confirmados programables, reprogramar para el nuevo barrio informando claramente la actualización; si el nuevo barrio no tiene horarios programables, detener la programación explicando el motivo sin conservar alertas del barrio anterior; si estaban pausados, mantener el estado pausado vinculado al nuevo barrio.
  2. Modificación de la anticipación elegida: actualizar de inmediato la programación activa o la referencia visual en pausa.
  3. Cambios en los horarios publicados del barrio activo en `002`: actualizar, agregar o cancelar las alertas locales para reflejar exactamente los turnos vigentes (o detener la programación con aviso explícito si el calendario pasó a no confirmado, incompleto o sin turnos).
  4. Reapertura o regreso a la aplicación: validar coherencia entre el estado guardado localmente, los permisos vigentes del sistema operativo y los turnos futuros programables del barrio activo.

#### Permisos just-in-time y alternativa ante permiso denegado

- **FR-008**: El sistema NO DEBE solicitar permiso de notificaciones al abrir la aplicación por primera vez ni durante consultas pasivas; la solicitud de permiso del sistema operativo DEBE activarse únicamente *just-in-time* cuando la persona intente activar o reprogramar un recordatorio, precedida por una explicación comprensible en español de Loja del motivo del permiso y de que no requiere registro ni ubicación.
- **FR-009**: Ante denegación del permiso (primera negativa, denegación permanente o revocación posterior desde ajustes del sistema), el sistema DEBE:
  1. Mostrar explícitamente el estado `"Permiso no concedido"` combinando icono, texto descriptivo y color de apoyo.
  2. Abstenerse terminantemente de afirmar o dar a entender que la alerta quedó programada o activa en segundo plano.
  3. Ofrecer una alternativa visual útil dentro de la aplicación (mostrando la hora sugerida de preparación calculada según la anticipación elegida y la próxima ventana estimada del barrio activo, junto con el tipo/color de funda).
  4. Incluir un acceso opcional a los ajustes del sistema operativo para que la persona pueda habilitar el permiso más adelante y una opción para reintentar/reprogramar al volver.

#### Honestidad de datos, estados de excepción y prohibición de simulaciones

- **FR-010**: Respetando estrictamente la verificabilidad de `001` y `002`, el sistema DEBE explicar la limitación y abstenerse de programar alertas locales cuando:
  1. No haya barrio activo seleccionado, el barrio haya dejado de ser vigente o no sea verificable (`001`).
  2. El barrio activo no tenga horarios publicados o no cuente con turnos programables (`002`).
  3. La información del barrio o del horario esté en estado `no confirmado` (`"Pendiente de confirmación municipal"`) o `incompleto` (`"Información incompleta o sin confirmar"`).
  4. Un turno carezca de ventana horaria estimada confirmada (prohibido inventar horas de inicio o duración por defecto).
- **FR-011**: Cuando el barrio y su calendario estén confirmados y tengan turnos programables, pero los datos utilizados provengan de copia guardada sin conexión (`"Datos guardados sin conexión"`) y/o superen el umbral de vigencia (`> 30 días` para horarios en `002` o `> 90 días` para barrios en `001`), el sistema DEBE permitir programar o mantener las alertas basadas en ese último registro confirmado mostrando de forma persistente y explícita la advertencia correspondiente (conservando la fuente oficial y fecha de actualización original), indicando que los datos pueden haber cambiado y ofreciendo reintentar la actualización en línea.
- **FR-012**: El sistema tiene estrictamente PROHIBIDO utilizar simulaciones o temporizadores en memoria presentados como notificaciones reales del sistema operativo, así como mostrar el estado `"Recordatorios activos"` antes de que el sistema operativo confirme que la programación fue aceptada sin error.
- **FR-013**: El sistema DEBE contemplar y comunicar en español natural de Loja, mediante indicador multimodal (icono + texto + color de apoyo) y al menos una acción útil para continuar, los ocho estados obligatorios:
  1. Sin barrio activo,
  2. Sin horarios programables (sin calendario, no confirmado, incompleto o sin ventana horaria confirmada),
  3. Permiso no concedido / denegado,
  4. Sin recordatorios configurados,
  5. Recordatorios activos,
  6. Recordatorios pausados,
  7. Datos en caché y/o vencidos (> umbral vigente de `002`) al programar o consultar,
  8. Error del dispositivo al programar, reprogramar o cancelar alertas.

#### UX móvil, accesibilidad y verificación nativa

- **FR-014**: Toda la experiencia de recordatorios DEBE diseñarse primero para pantallas móviles en español cotidiano de Loja, respetando las zonas seguras de la pantalla, en disposición vertical de una columna con controles táctiles de al menos `48×48 dp` (equivalente accesible en iOS) y sin desbordamientos, solapamientos ni cortes de texto con texto ampliado al `200%` en pantallas desde `320×640`.
- **FR-015**: Todos los indicadores de estado, tipos de funda, avisos de estimación/permiso/error y controles de acción DEBEN combinar icono y texto descriptivo sin depender únicamente del color, y ser completamente operables mediante lector de pantalla con etiquetas, roles y estados anunciables de forma ordenada.
- **FR-016**: Dado que la previsualización en navegador web no valida permisos de notificación ni programación nativa en segundo plano, la especificación DEBE respaldarse en una estrategia de verificación real sobre emulador Android, simulador iOS o dispositivo móvil físico para comprobar permisos (*just-in-time* y denegación permanente), apertura de ajustes del sistema, entrega real de alertas locales en segundo plano o pantalla bloqueada, pausa, reprogramación y cancelación efectiva.

#### Alcance, exclusiones y fuentes de datos

- **FR-017**: **Alcance incluido**: Configuración de anticipación, solicitud *just-in-time* de permisos, programación, pausa, reinicio/reprogramación y cancelación de recordatorios locales reales en el dispositivo sobre el barrio activo (`001`) y sus horarios/fundas confirmados (`002`), reconciliación ante cambios, persistencia local sin cuentas, alternativa visual ante permiso denegado, estados de excepción y accesibilidad móvil.
- **FR-018**: **Exclusiones explícitas**: No incluye notificaciones push remotas desde la nube ni lógica automática en servidor remoto; tampoco incluye creación de cuentas, autenticación, sincronización en la nube de preferencias personales, seguimiento en vivo del camión o modo simulación de recorrido (`005-estado-recorrido-y-simulacion`), ni recolección automática de GPS en segundo plano.
- **FR-019**: **Fuentes de datos declaradas**: Los horarios, ventanas estimadas, fundas, fuentes oficiales y fechas de actualización se leen exclusivamente de los registros municipales de solo lectura de `001` y `002` (y su respaldo local en caché), mientras que las preferencias y estado de los recordatorios residen únicamente en almacenamiento local del dispositivo; no se emplean fuentes de simulación ni perfiles remotos.

### Key Entities *(include if feature involves data)*

- **Preferencia Local de Recordatorios (`ConfiguracionRecordatorios`)**: Estado y preferencia guardados únicamente en el dispositivo de la persona usuaria. Atributos esenciales: estado del flujo (`sin configurar`, `activo`, `pausado`), anticipación elegida antes de la hora estimada de inicio, identificador del barrio vinculado y marca temporal de la última actualización o reconciliación local.
- **Turno Programable (`TurnoProgramable`)**: Derivación verificable de un turno oficial de `002` apto para generar alerta local. Atributos esenciales: identificador estable del turno, día de la semana, hora de inicio estimada confirmada, hora de fin estimada, nombre oficial y clave visual de funda, hora calculada del próximo aviso en hora local de Loja, y respaldo de fiabilidad/origen del calendario (`confirmado vigente`, `caché`, `vencido`).
- **Estado Integral de Recordatorios (`EstadoRecordatorios`)**: Representación honesta del estado actual mostrado en pantalla que combina la disponibilidad del barrio (`001`), la verificabilidad del calendario (`002`), el estado del permiso de notificaciones del sistema operativo, la configuración local de la persona y cualquier error real del programador del dispositivo.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 100% de las personas usuarias de prueba con barrio activo y horario confirmado logra elegir su anticipación y activar sus recordatorios locales (o visualizar la alternativa visual si decide denegar el permiso) en menos de 20 segundos desde la vista de su barrio, sin crear cuenta ni conceder permisos de ubicación.
- **SC-002**: El 100% de los intentos de activar recordatorios en instalación limpia solicita el permiso de notificaciones únicamente al intentar programar la alerta (0 solicitudes al abrir la app) e incluye explicación previa en español de Loja.
- **SC-003**: El 100% de las acciones de pausar, reiniciar/reprogramar y cancelar se refleja de inmediato en la interfaz y en las alertas reales del sistema operativo, conservando las preferencias únicamente en almacenamiento local tras cerrar y reabrir la aplicación.
- **SC-004**: En el 100% de las pruebas de cambio de barrio, cambio de anticipación, actualización de horario del barrio activo o retiro del barrio del catálogo, las alertas previas obsoletas se cancelan de inmediato y cero usuarios reciben alertas de un barrio distinto al barrio activo.
- **SC-005**: En el 100% de los escenarios sin barrio activo, sin horarios publicados, barrio/horario `no confirmado` o `incompleto`, turno sin ventana horaria confirmada, permiso denegado (simple o permanente), caché/datos vencidos (> 30 días de `002`) y error del dispositivo, el sistema comunica explícitamente el estado real mediante icono + texto + color, ofrece una acción útil para continuar y produce cero alertas inventadas ni afirmaciones falsas de alertas activas en segundo plano.
- **SC-006**: Al recorrer todos los estados y controles de recordatorios con lector de pantalla activo, controles táctiles de al menos `48×48 dp` y texto ampliado al `200%` en una pantalla móvil pequeña de `320×640`, el 100% de la información, advertencias y acciones resulta enfocable, operable y legible dentro de las zonas seguras sin desbordamientos ni textos recortados.
- **SC-007**: El 100% de las validaciones nativas críticas (permiso *just-in-time*, denegación permanente con apertura de ajustes, entrega real de alerta local en segundo plano o pantalla bloqueada, pausa, reprogramación y cancelación) pasa verificación comprobada en emulador Android o dispositivo físico/simulador iOS, sin depender de previsualizaciones en navegador web.

## Assumptions

- Esta funcionalidad depende directamente del barrio activo gestionado por `001-seleccion-barrio-y-base-datos` (umbral de vigencia de barrio de 90 días) y de los horarios y fundas consultados mediante `002-horarios-y-funda-por-barrio` (umbral de vigencia de horario de 30 días), manteniéndose en modo de solo lectura sobre los datos municipales y evaluando las fechas y horas en la hora local de Loja (Ecuador, UTC-5).
- La validación técnica en navegador web solo se emplea para inspección rápida de diseño visual y textos; toda prueba de aceptación de permisos del sistema operativo y entrega de alertas locales en segundo plano se ejecuta obligatoriamente en emulador Android, simulador iOS o dispositivo móvil físico real.
