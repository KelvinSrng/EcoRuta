<!--
Sync Impact Report:
- Version change: 2.0.0 → 2.1.0 (MINOR: incorporación de la sección Planned Specifications & MVP Scope con el mapa oficial de 5 especificaciones planificadas para EcoRuta Loja v1/MVP)
- Modified principles:
  - Ninguno (los principios I–VII y las reglas de Flutter/Dart + Firebase Cloud Firestore se mantienen sin cambios).
- Added sections:
  - Planned Specifications & MVP Scope (define el plan base de 5 especificaciones numeradas 001–005 y criterios de orden, independencia y control de alcance).
- Removed sections:
  - Ninguna.
- Templates requiring updates:
  - ✅ .specify/templates/plan-template.md (revisado: compatible sin cambios)
  - ✅ .specify/templates/spec-template.md (revisado: compatible sin cambios)
  - ✅ .specify/templates/tasks-template.md (revisado: compatible sin cambios)
  - ✅ CONSTITUTION.md (actualizado en la raíz para mantener paridad exacta con .specify/memory/constitution.md)
- Follow-up TODOs:
  - Ninguno.
-->

# Constitución de EcoRuta Loja

EcoRuta Loja ayuda a las personas de Loja a prepararse para la recolección de residuos: entender qué funda corresponde, consultar el estado del recorrido y decidir cuándo sacar sus residuos. La confianza en la información, la privacidad y la facilidad de uso desde el teléfono son requisitos centrales e innegociables del producto.

## Core Principles

### I. Móvil primero, accesibilidad y español local

- La interfaz DEBE diseñarse primero para teléfonos móviles, con navegación directa, controles táctiles cómodos (objetivos mínimos recomendados de 48×48 dp en Android / 44×44 pt en iOS), respeto a áreas seguras (`SafeArea`) y tipografía legible en pantallas pequeñas.
- El español DEBE ser el idioma principal de toda la aplicación, utilizando terminología comprensible en Loja (por ejemplo: “barrio”, “camión recolector” y “funda”).
- El usuario DEBE poder elegir y consultar su barrio manualmente; el acceso a la ubicación del dispositivo NO DEBE ser un requisito para las funciones básicas.
- Las interacciones esenciales DEBEN ser accesibles mediante lector de pantalla (`Semantics` con etiquetas, roles y estados anunciables para TalkBack y VoiceOver), mantener contraste suficiente y no depender únicamente del color para transmitir significado.
- **Justificación**: La ciudadanía consulta la aplicación en movimiento y desde dispositivos variados; exigir GPS o usar jerga técnica excluye a usuarios reales.

### II. Verificabilidad y trazabilidad de la información

- El sistema DEBE distinguir de forma explícita —tanto en la interfaz como en los modelos de dominio en Dart con *null safety* estricto— entre información municipal confirmada en Cloud Firestore, estimaciones, datos en caché local (incluida la caché offline de Firestore) y contenido de demostración.
- La aplicación NO DEBE presentar una ruta, horario, distancia, tipo de funda ni hora de llegada como dato real si no existe una fuente vigente identificada que lo respalde.
- Todo dato municipal almacenado o consultado desde Cloud Firestore DEBE registrar su fuente (`source`) y fecha de última actualización (`updatedAt`); si los datos faltan, provienen de caché sin confirmación reciente o están vencidos, la interfaz DEBE indicarlo claramente y NO DEBE reemplazarlos por valores inventados o por defecto silenciosos.
- Las horas de llegada y ventanas de paso DEBEN tratarse y comunicarse como estimaciones, nunca como garantías, explicando cualquier limitación relevante.
- **Justificación**: La confianza pública se pierde de inmediato si una estimación o dato desactualizado se presenta como confirmación oficial.

### III. Aislamiento estricto de simulaciones y demostraciones

- Toda ruta, ubicación, notificación o contenido de muestra DEBE llevar una etiqueta visible y persistente como “Simulación”, “Demo” o “Dato de ejemplo”.
- Una animación o temporizador dentro de la aplicación NO DEBE describirse como una notificación enviada por el sistema operativo ni como seguimiento GPS en vivo.
- La aplicación NO DEBE afirmar que una alerta está programada, entregada o activa en segundo plano hasta que la capacidad nativa exista y haya sido verificada en el dispositivo o emulador objetivo.
- Los flujos de demostración DEBEN poder reiniciarse en cualquier momento, permanecer aislados en memoria o en fuentes demo dedicadas y NO DEBEN escribir en colecciones de producción de Cloud Firestore ni alterar preferencias reales del usuario.
- **Justificación**: Evitar que demostraciones académicas o prototipos induzcan a error sobre la cobertura real del servicio municipal o contaminen la base de datos.

### IV. Privacidad, permisos y control del usuario

- La aplicación DEBE aplicar minimización de datos: solicitar únicamente la información necesaria para una función explicada previamente al usuario, NO exigir registro ni inicio de sesión obligatorio para las consultas ciudadanas y NO recopilar ubicación precisa por defecto.
- Los permisos del sistema (ubicación, notificaciones) DEBEN solicitarse justo en el momento necesario (*just-in-time*) con explicación previa y ofrecer siempre una alternativa útil si el permiso se deniega.
- NO SE DEBE persistir dirección exacta, historial de ubicación ni seguimiento en segundo plano —ni en dispositivo ni en Cloud Firestore— sin una necesidad documentada en especificación, consentimiento explícito del usuario y política de retención definida.
- Las preferencias personales simples (como el barrio seleccionado o la configuración de recordatorios) DEBEN mantenerse en almacenamiento local del dispositivo; cualquier sincronización de datos personales en Firebase requiere justificación en especificación, cifrado, autenticación adecuada y reglas de privacidad aprobadas.
- **Justificación**: La utilidad ciudadana no requiere cuentas obligatorias, vigilancia ni perfilamiento de domicilios.

### V. Guía de residuos responsable y contextualizada por barrio

- Las instrucciones sobre clasificación de residuos, tipo de funda y recolección DEBEN basarse en información oficial vigente del Municipio de Loja.
- La guía DEBE mostrar su fuente y fecha de actualización junto al contenido siempre que esos datos estén disponibles.
- Si la clasificación de un residuo o la regla de un sector no está confirmada, la aplicación DEBE indicarlo explícitamente y abstenerse de emitir una instrucción municipal categórica.
- NO SE DEBE asumir ni extrapolar automáticamente que el calendario o tipo de funda de un barrio aplica a otro barrio distinto sin respaldo documental.
- **Justificación**: Una indicación incorrecta provoca multas, rechazo de recolección o mezcla indebida de desechos.

### VI. Experiencia predecible, resiliente y accesible

- Los textos DEBEN ser directos, los estados inequívocos y las acciones de alertas o recordatorios (configurar, pausar, reiniciar o cancelar) DEBEN ser claramente reversibles.
- Toda pantalla o flujo dependiente de Cloud Firestore, red o permisos DEBE contemplar y comunicar explícitamente los estados de carga, error, falta de conexión (indicando cuando se muestren datos en caché), permiso denegado y ausencia o vencimiento de datos, incluyendo una acción útil para continuar.
- Todo estado visual DEBE combinar color con texto o iconos descriptivos; el color por sí solo (rojo, verde, ámbar) NO DEBE ser el único portador de significado.
- La navegación, los nombres de acciones y la identidad visual DEBEN mantenerse consistentes entre pantallas.
- **Justificación**: En situaciones cotidianas y con conectividad intermitente, la claridad operativa reduce errores del usuario.

### VII. Simplicidad, arquitectura tipada y evolución gradual

- Se DEBE priorizar la solución más simple que cumpla la especificación (YAGNI), evitando incorporar módulos, dependencias de terceros o servicios en la nube innecesarios.
- La base tecnológica oficial DEBE ser **Flutter** con **Dart** (*sound null safety* y análisis estático estricto) y **Firebase (Cloud Firestore)** como base de datos compartida para rutas, horarios, barrios y guías municipales. Cualquier cambio de framework móvil o de motor de base de datos DEBE justificarse en una especificación/plan con su análisis de costos de migración.
- Dentro de Firebase, NO SE DEBE habilitar servicios adicionales (como Firebase Auth obligatorio, Cloud Functions, Realtime Database, Analytics o Crashlytics) ni crear un backend paralelo mientras Cloud Firestore y el almacenamiento local cubran la necesidad aprobada; toda ampliación requiere necesidad funcional documentada, responsable identificado y reglas de privacidad definidas.
- La arquitectura en Flutter DEBE separar explícitamente los repositorios de Cloud Firestore, la persistencia local de preferencias/caché y los proveedores de datos de demostración/simulación para impedir su mezcla accidental.
- **Justificación**: Mantener baja la complejidad operativa con un único código móvil multiplataforma y una base de datos gestionada, sin sacrificar rigor de datos ni privacidad.

## Technology Stack & Constraints

- **Base tecnológica móvil**: Aplicación desarrollada con **Flutter** y **Dart** bajo *sound null safety*, análisis estático estricto en `analysis_options.yaml` (`flutter_lints` o reglas equivalentes con advertencias clave tratadas como errores) y prohibición de `dynamic` injustificado en modelos de dominio.
- **Base de datos y persistencia**:
  - **Datos compartidos**: **Firebase (Cloud Firestore)** para almacenar y consultar datos municipales estructurados (barrios, rutas, horarios, tipos de funda y guías de clasificación), con persistencia offline de Firestore configurada y metadatos explícitos de frescura (`source`, `updatedAt`, estado de caché).
  - **Preferencias locales**: Almacenamiento local del dispositivo (p. ej., `shared_preferences`) para preferencias simples sin cuenta de usuario; cualquier credencial o dato sensible futuro DEBE usar almacenamiento cifrado (`flutter_secure_storage`).
- **Seguridad en Firebase**:
  - Todo acceso a Cloud Firestore DEBE estar protegido por **Reglas de Seguridad (`firestore.rules`)** explícitas basadas en mínimo privilegio (lectura pública acotada únicamente a catálogos municipales aprobados y prohibición de escrituras no autorizadas desde el cliente).
  - Los archivos de configuración del cliente Firebase (`google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`) NO DEBEN incluir claves administrativas ni secretos de servidor; las operaciones privilegiadas o cargas administrativas de datos municipales DEBEN ejecutarse fuera de la app ciudadana con credenciales seguras.
- **Modelado de procedencia de datos**: Los tipos e interfaces en Dart DEBEN distinguir explícitamente en tiempo de compilación entre dato municipal confirmado (`source` y `updatedAt`), estimación, dato proveniente de caché local/offline y dato de demostración/simulación.
- **Alcance de Flutter Web vs. verificación nativa**: La compilación web de desarrollo (`flutter run -d chrome`) puede usarse para previsualizar diseño, textos y flujos generales de interfaz, pero NO sustituye la verificación de funciones nativas (permisos, ubicación, sonido, notificaciones locales/push, almacenamiento seguro o comportamiento offline en segundo plano) en Android e iOS.
- **Integraciones externas adicionales**: Cualquier fuente o servicio externo complementario a Firebase DEBE declarar fuente, propietario, contrato de datos, tiempos de espera (*timeouts*), manejo explícito de errores y gestión segura de credenciales mediante variables de entorno o configuración por sabor (*flavors*), sin secretos incrustados en el código fuente.
- **Higiene y seguridad**: Queda prohibido incluir secretos, claves privadas de servicio (*service account JSON*), tokens, direcciones reales o datos personales en el repositorio, registros (*logs*), capturas de pantalla o datos de prueba (`fixtures`).

## Development Workflow & Quality Gates

- **Flujo guiado por especificación**: Antes de implementar una funcionalidad, DEBE existir una especificación (`/speckit-specify`) que defina problema, usuarios, alcance, exclusiones, fuente de datos (Cloud Firestore, almacenamiento local o simulación) y criterios de aceptación verificables.
- **Cobertura obligatoria de estados de excepción**: Toda especificación y diseño DEBE cubrir, además del flujo principal, los estados de datos ausentes o vencidos, pérdida de conexión (incluyendo lectura desde caché offline de Firestore), permiso denegado y acciones de pausa o cancelación cuando corresponda.
- **Compuerta de diseño (`Constitution Check`)**: Todo plan técnico (`/speckit-plan`) DEBE evaluar explícitamente el cumplimiento de los siete principios antes de iniciar la investigación técnica y revalidarlo tras el diseño de datos, esquemas de Firestore y contratos; cualquier desviación o complejidad adicional DEBE registrarse en la tabla `Complexity Tracking` del plan.
- **Validaciones automatizadas mínimas**: Todo cambio de código en Flutter/Dart y Firebase DEBE superar antes de darse por terminado:
  1. Análisis estático sin errores (`flutter analyze` / `dart analyze`).
  2. Verificación de formato consistente (`dart format --output=none --set-exit-if-changed .`).
  3. Pruebas automatizadas acordes al alcance (`flutter test`): pruebas unitarias sobre lógica de dominio, frescura/procedencia de datos y serialización Firestore, además de pruebas de *widgets* que verifiquen estados de carga, error, sin conexión, permiso denegado y etiquetas visibles de simulación.
  4. Validación de reglas e índices de Firestore (p. ej., con **Firebase Local Emulator Suite**) siempre que se modifiquen colecciones, consultas o `firestore.rules`.
- **Verificación en dispositivo o emulador**: Las funcionalidades que dependan de permisos, ubicación, sonido o notificaciones del sistema DEBEN probarse en los dispositivos físicos, emuladores Android o simuladores iOS declarados en la especificación; la revisión en navegador web no valida estas compuertas.
- **Validación de fuentes reales**: Ninguna función que muestre datos municipales reales desde Cloud Firestore puede darse por terminada sin verificar su fuente, fecha de actualización, reglas de acceso, esquema esperado y comportamiento ante fallo, modo offline o expiración de esa fuente.

## Planned Specifications & MVP Scope

El alcance planificado para la primera versión funcional (MVP) de **EcoRuta Loja** se organiza en **5 especificaciones independientes** bajo `specs/`, ejecutadas de forma incremental con `/speckit-specify`:

1. **`001-seleccion-barrio-y-base-datos`** *(Base técnica y privacidad)*: Configuración inicial de Flutter + Firebase Cloud Firestore (`firestore.rules`, persistencia offline y modelos tipados con `source` y `updatedAt`), junto con la selección manual de barrio y persistencia local en el dispositivo sin registro ni GPS obligatorio.
2. **`002-horarios-y-funda-por-barrio`** *(Núcleo de consulta)*: Consulta de días de recolección, ventanas horarias estimadas y color/tipo de funda correspondiente al barrio elegido, cubriendo estados de carga, modo offline/caché y datos vencidos o faltantes.
3. **`003-guia-clasificacion-residuos`** *(Guía responsable)*: Guía oficial del Municipio de Loja sobre clasificación de residuos por tipo de funda, mostrando fuente, fecha de actualización y aviso explícito cuando un residuo no tenga clasificación confirmada.
4. **`004-recordatorios-locales`** *(Alertas configurables)*: Creación, pausa, reinicio y cancelación de recordatorios locales antes de la recolección, con solicitud de permisos *just-in-time* y alternativa visual ante permiso denegado.
5. **`005-estado-recorrido-y-simulacion`** *(Seguimiento y demostración)*: Consulta del estado del recorrido del camión recolector y modo de demostración/simulación claramente etiquetado (`Simulación` / `Demo`), reiniciable y aislado de las colecciones de producción de Cloud Firestore.

- **Regla de control de alcance**: Las especificaciones `001` a `004` conforman el núcleo operativo mínimo del MVP y `005` completa la experiencia de estado del recorrido bajo aislamiento estricto de simulaciones (Principio III). Cada especificación DEBE ser verificable de forma independiente antes de avanzar a la siguiente; incorporar nuevas funcionalidades fuera de estas 5 especificaciones durante el MVP requiere justificación explícita y actualización de esta sección mediante enmienda `MINOR`.

## Governance

- **Supremacía constitucional**: Esta constitución rige todas las especificaciones, planes técnicos, listas de tareas, implementaciones y revisiones de EcoRuta Loja, prevaleciendo sobre cualquier práctica informal o atajo técnico. No se permiten excepciones silenciosas.
- **Gestión de desviaciones**: Si una especificación o plan entra en conflicto con un principio, DEBE corregirse la propuesta o tramitarse una enmienda constitucional explícita antes de implementar. Toda complejidad arquitectónica excepcional aprobada en un plan DEBE quedar documentada en `Complexity Tracking` con su justificación y alternativa descartada.
- **Procedimiento de enmienda y versionado semántico**:
  - Toda enmienda DEBE documentar el motivo del cambio, su impacto en especificaciones y plantillas dependientes, actualizar el historial (Sync Impact Report) y obtener aprobación explícita del equipo responsable.
  - La versión sigue **Semantic Versioning (`MAJOR.MINOR.PATCH`)**:
    - `MAJOR`: eliminación o redefinición incompatible de principios, stack tecnológico o reglas de gobernanza.
    - `MINOR`: incorporación de un nuevo principio/sección o expansión material de reglas técnicas y de validación.
    - `PATCH`: aclaraciones de redacción, correcciones tipográficas o ajustes no semánticos.
  - Cada enmienda DEBE actualizar la fecha `Last Amended` en formato ISO `YYYY-MM-DD`.
- **Revisión de cumplimiento**: Toda revisión de plan (`/speckit-plan`), análisis cruzado (`/speckit-analyze`) y revisión de código/PR DEBE verificar explícitamente el cumplimiento de estas reglas. Los datos de prueba, emuladores locales o simulaciones nunca autorizan afirmar que existe cobertura municipal real.

**Version**: 2.1.0 | **Ratified**: 2026-11-12 | **Last Amended**: 2026-11-13
