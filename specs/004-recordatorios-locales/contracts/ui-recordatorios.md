# Contrato de interfaz: Recordatorios locales configurables

**Feature**: `004-recordatorios-locales` | **Idioma**: español cotidiano de Loja | **Fuente de textos**: `lib/core/textos/textos_es.dart`

---

## 1. Puntos de entrada y ruta dedicada (aclaración Q1)

- **Ruta dedicada**: `/recordatorios` (`RecordatoriosScreen`).
- **Tarjeta resumen compacta en `"Tu barrio en Loja"` (`BarrioActivoScreen`)**:
  - Widget `TarjetaResumenRecordatorios` ubicado directamente debajo de `SeccionHorariosBarrio` (cuando el barrio está activo) y accesible también como estado informativo en `BarrioSinSeleccion`, `BarrioYaNoVigente` y `BarrioNoVerificable` (sin emitir claves `texto_fuente_barrio` ni `texto_actualizado_barrio` en estados no confirmados).
  - Muestra en formato compacto multimodal (**icono + texto + color**):
    - Título: `"Recordatorios locales"`
    - Resumen de estado actual (ej. `"Activos · 30 min antes"`, `"Pausados"`, `"Sin configurar"`, `"Permiso no concedido"`, `"Sin horarios programables"`, `"Sin barrio activo"`, `"Error al programar o cancelar"` + etiqueta de advertencia si caché/vencido).
    - Próximo aviso o instrucción breve (si aplica).
    - Botón `>= 48×48 dp` (`"Configurar recordatorios"` / `"Gestionar recordatorios"` / `"Ver detalle"`) que navega a `/recordatorios`.
- **En `"Elige tu barrio"` (`SeleccionBarrioScreen`)**: se mantiene intacto `boton_funciones_deshabilitado` (`"Horarios, funda y recordatorios"`) para compatibilidad estricta con `001 FR-002a`.

---

## 2. Estructura de `RecordatoriosScreen` (`/recordatorios`)

Columna vertical única dentro de `SafeArea` y `SingleChildScrollView`:

1. **Barra superior (`AppBar`)**: título `"Recordatorios locales"`.
2. **Encabezado contextual del barrio** (cuando existe barrio activo): nombre oficial del barrio + aviso breve `"Las horas son estimaciones referenciales, nunca una garantía de paso del camión."`.
3. **Banner de advertencia de frescura / caché / turnos excluidos (`Q4`, `FR-002`, `FR-011`)** — visible de forma persistente cuando `advertencia.requiereAdvertencia == true`:
   - Si `desdeCache`: icono `Icons.cloud_off` + `"Datos guardados sin conexión"` (estilo gris `ColoresEstado.grisCache*`).
   - Si `horarioVencido` (> 30 días de `002`) o `barrioVencido` (> 90 días de `001`): icono `Icons.warning_amber_rounded` + `"Información vencida: puede haber cambiado"` (estilo ámbar `ColoresEstado.ambarAviso*`).
   - Si `cantidadTurnosExcluidos > 0` (calendario mixto): icono `Icons.info_outline` + `"Información incompleta o sin confirmar"` aclarando que los turnos sin ventana estimada o funda confirmada fueron excluidos sin inventar horas.
   - Fuente oficial + fecha de actualización original + aviso `"Estos recordatorios usan los últimos datos confirmados disponibles y pueden haber cambiado."` (si aplica caché/vencido) + botón `"Reintentar"`.
4. **Banner de reconciliación reciente** (opcional tras `Q3` / actualización): p. ej. `"Recordatorios actualizados para {nombreBarrio}."` con icono + texto + color.
5. **Tarjeta principal de estado** (uno de los 8 estados obligatorios de `FR-013`, siempre con icono + texto + color y `Semantics` anunciable).
6. **Selector unificado de anticipación (`Q2`, `Q5`)** (visible en estados programables y permiso denegado para la alternativa visual):
   - Título: `"¿Con cuánta anticipación te avisamos?"`
   - 4 opciones táctiles `>= 48×48 dp` (`RadioListTile` / chips accesibles en columna o `Wrap`):
     - `"15 minutos antes"`
     - `"30 minutos antes"` *(sugerida por defecto)*
     - `"1 hora antes"`
     - `"2 horas antes"`
7. **Alternativa visual o resumen de próximos avisos calculados**:
   - Cuando está activo/sin configurar/pausado: muestra el próximo aviso destacado (día/hora local de Loja, aclaración si cruza medianoche `Ej. aviso la noche anterior para mañana`, `BadgeFunda` + ventana horaria estimada referencial) y la lista de todos los turnos programables del barrio.
   - Cuando el permiso fue denegado (`FR-009`): muestra la tarjeta **Alternativa visual en la app** (`"Guía visual de preparación (sin alertas en segundo plano)"`) indicando exactamente a qué hora preparar la funda según la anticipación elegida y la próxima ventana estimada, aclarando que **no hay alertas programadas en segundo plano**.
8. **Botones de acción reversibles (`>= 48×48 dp`)** según estado.

---

## 3. Matriz completa de los 8 estados obligatorios (`FR-013`)

| # | Estado | Icono + color | Mensaje clave (español Loja) | Afirma alerta activa en 2.º plano | Acciones principales (`>= 48 dp`) |
|---|--------|---------------|------------------------------|-----------------------------------|-----------------------------------|
| 1 | Sin barrio activo | `Icons.location_city_outlined` (ámbar) | `"Elige primero tu barrio en Loja para configurar recordatorios."` (o aviso `"Barrio ya no vigente"`) | No | `"Elegir barrio"` / `"Reintentar"` |
| 2 | Sin horarios programables | `Icons.event_busy_outlined` (ámbar) | Explica motivo exacto (`sin calendario publicado`, `Pendiente de confirmación municipal`, `Información incompleta o sin confirmar`, `sin ventana horaria estimada` o `error/sin conexión`) | No | `"Reintentar"` / `"Cambiar barrio"` |
| 3 | Permiso no concedido / denegado | `Icons.notifications_off_outlined` (ámbar oscuro / rojo suave) | `"Permiso de notificaciones no concedido. Tus alertas NO están activas en segundo plano."` + Alternativa visual dentro de la app | **Prohibido** | `"Abrir ajustes del sistema"` + `"Intentar activar permiso"` (si no es web) / `"Reintentar"` |
| 4 | Sin recordatorios configurados | `Icons.notifications_none_outlined` (gris/neutro) | `"Todavía no tienes recordatorios activos para este barrio."` | No | Selector de anticipación + `"Activar recordatorios"` |
| 5 | Recordatorios activos | `Icons.notifications_active` (verde confirmado) | `"Recordatorios activos"` + próximo aviso (`"Próximo aviso: ..."`), anticipación, funda y carácter referencial | Sí (solo tras confirmación real del SO) | Cambiar anticipación + `"Pausar recordatorios"` + `"Reprogramar"` + `"Cancelar definitivamente"` |
| 6 | Recordatorios pausados | `Icons.pause_circle_outline` (gris/ámbar) | `"Recordatorios pausados"` + `"Conservamos tu anticipación elegida ({anticipacion}), pero no recibirás avisos hasta reanudar."` | No | `"Reanudar recordatorios"` + Cambiar anticipación + `"Cancelar definitivamente"` |
| 7 | Datos en caché / vencidos al programar | `Icons.cloud_off` / `Icons.warning_amber_rounded` (gris / ámbar) | `"Datos guardados sin conexión"` y/o `"Información vencida: puede haber cambiado"` + fuente y fecha original | Según estado (solo si SO confirmó) | `"Reintentar"` (actualizar en línea) + flujo normal (`Q4`) |
| 8 | Error del dispositivo al programar / cancelar | `Icons.error_outline` (rojo error) | `"No pudimos {programar / reprogramar / cancelar} tus recordatorios en este teléfono."` + `"No afirmamos cambios hasta completarlo."` | **Prohibido** si falló al programar | `"Reintentar"` + `"Pausar"` / `"Cancelar definitivamente"` |

---

## 4. Explicación previa *just-in-time* (`FR-008`)

Al pulsar `"Activar recordatorios"` o `"Reanudar"` cuando el permiso no está concedido (y no es denegado permanentemente ni Web):
- Mostrar diálogo modal accesible (`AlertDialog` con scroll seguro para escala `200%` en `320×640`):
  - **Título**: `"Activar avisos en tu teléfono"`
  - **Cuerpo**: `"EcoRuta Loja te enviará recordatorios locales antes de la hora estimada de recolección en tu barrio. No necesitas crear cuenta, iniciar sesión ni activar tu ubicación (GPS)."`
  - **Botones (`>= 48×48 dp`)**: `"Ahora no"` (cierra sin solicitar permiso del SO y sin afirmar activación) y `"Continuar"` (solicita el permiso del SO).

---

## 5. Reglas de accesibilidad y diseño móvil (`FR-014`, `FR-015`)

- `SafeArea` y columna única con `SingleChildScrollView`; uso de `Wrap` o `Expanded` para evitar desbordes horizontales con `textScaler: 2.0` en viewport `320×640`.
- Todas las tarjetas interactivas y botones cumplen altura mínima `48.0` dp (`TemaApp.alturaTactilMinima`).
- Indicadores de estado utilizan `Semantics(container: true, liveRegion: true)` en anuncios de carga, cambios de estado, errores y denegación de permisos.
- Ningún estado ni funda depende únicamente del color: cada elemento combina icono + texto explícito + color de alto contraste.
