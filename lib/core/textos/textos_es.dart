abstract final class TextosEs {
  static const String appTitle = 'EcoRuta Loja';

  static const String tabInicio = 'Inicio';
  static const String tabGuia = 'Guía';
  static const String tabAlertas = 'Alertas';
  static const String tabRecorrido = 'Recorrido';

  static const String heroBienvenidaTitulo =
      'Recolección de residuos en Loja, clara y a tiempo';
  static const String heroBienvenidaSubtitulo =
      'Consulta los días de recolección, qué funda usar según tu sector y configura recordatorios.';
  static const String todasLasParroquias = 'Todas';
  static const String filtrarPorParroquia = 'Filtrar por parroquia';
  static const String cambiar = 'Cambiar';

  static const String seleccionTitulo = 'Elige tu barrio';
  static const String barrioActivoTitulo = 'Tu barrio en Loja';

  static const String buscarBarrioLabel = 'Buscar barrio';
  static const String buscarBarrioHint = 'Nombre, parroquia o sector';
  static const String limpiarBusqueda = 'Limpiar búsqueda';
  static const String cambiarBarrio = 'Cambiar barrio';
  static const String elegirOtroBarrio = 'Elegir otro barrio';
  static const String elegirBarrio = 'Elegir barrio';
  static const String reintentar = 'Reintentar';

  static const String indicadorVigente = 'Información municipal confirmada';
  static const String indicadorCache = 'Datos guardados sin conexión';
  static const String indicadorVencido =
      'Información vencida: puede haber cambiado';
  static const String indicadorNoConfirmado =
      'Pendiente de confirmación municipal';
  static const String indicadorIncompleto =
      'Información incompleta o sin confirmar';

  static const String cargandoBarrios = 'Cargando barrios…';
  static const String sinConexionSinDatos =
      'No tienes conexión y aún no hay barrios guardados en tu teléfono.';
  static const String errorTiempoAgotado =
      'La consulta está tardando demasiado. Revisa tu conexión e intenta de nuevo.';
  static const String errorServicio =
      'No pudimos consultar el catálogo de barrios en este momento.';
  static const String catalogoVacio =
      'Todavía no hay barrios registrados con cobertura municipal.';

  static String busquedaSinResultados(String busqueda) =>
      'No encontramos "$busqueda" en los barrios con cobertura registrada.';

  static const String barrioYaNoVigenteTitulo = 'Barrio ya no vigente';

  static String barrioYaNoVigenteSubtitulo(String nombreRespaldo) =>
      '$nombreRespaldo ya no figura en el catálogo vigente del Municipio.';

  static String barrioNoVerificable(String nombreRespaldo) =>
      'No pudimos verificar la información de $nombreRespaldo.';

  static const String funcionesDependientesSinBarrio =
      'Elige tu barrio para ver esta información.';
  static const String funcionesDependientesHint =
      'Horarios, tipo de funda y recordatorios se habilitan después de elegir tu barrio.';
  static const String proximasFuncionesTitulo =
      'Horarios, funda y recordatorios';
  static const String barrioSeleccionadoMensaje =
      'Barrio guardado en tu teléfono. Las consultas por barrio usarán esta selección.';
  static const String avisoSinPermisoUbicacion =
      'No necesitas activar tu ubicación ni crear cuenta para consultar tu barrio.';

  static String fuenteLabel(String fuente) => 'Fuente: $fuente';

  static String actualizadoLabel(String fechaFormateada) =>
      'Actualizado el $fechaFormateada';

  static String parroquiaLabel(String parroquia) => 'Parroquia: $parroquia';

  static String itemBarrioSemantics({
    required String nombreOficial,
    required String? parroquia,
    required String estado,
  }) {
    final String? parroquiaLimpia = parroquia?.trim();
    if (parroquiaLimpia != null && parroquiaLimpia.isNotEmpty) {
      return '$nombreOficial, parroquia $parroquiaLimpia, $estado. Botón, toca dos veces para elegir';
    }
    return '$nombreOficial, $estado. Botón, toca dos veces para elegir';
  }

  // --- Textos de horarios y fundas por barrio (002) ---

  static const String proximaRecoleccionTitulo = 'Próxima recolección';
  static const String calendarioSemanalTitulo = 'Calendario semanal del barrio';

  static const String hoy = 'Hoy';
  static const String manana = 'Mañana';

  static String proximoDia(String diaMinuscula) => 'Próximo $diaMinuscula';

  static String horarioEstimadoRango(String inicio, String fin) =>
      'Horario estimado: $inicio – $fin';

  static const String notaEstimacionReferencial =
      'Horario estimado (referencial): la hora de paso puede variar por tráfico, clima u operación municipal.';

  static const String ventanaConcluidaHoy = 'Ventana estimada concluida hoy';
  static const String horarioEstimadoNoDisponible =
      'Horario estimado no disponible';
  static const String fundaPendienteConfirmacion =
      'Funda pendiente de confirmación';

  static const String cargandoHorarios =
      'Cargando horarios y fundas del barrio…';
  static const String horarioSinPublicar =
      'Este barrio aún no tiene calendario de recolección publicado.';
  static const String horarioSinConexionSinDatos =
      'No tienes conexión y aún no hay horarios guardados para este barrio.';
  static const String horarioErrorTiempoAgotado =
      'La consulta de horarios está tardando demasiado. Revisa tu conexión e intenta de nuevo.';
  static const String horarioErrorServicio =
      'No pudimos consultar los horarios de este barrio en este momento.';

  // --- Textos de guía de clasificación de residuos (003) ---

  static const String guiaResiduosTitulo = 'Guía de residuos';
  static const String abrirGuiaSinBarrio = 'Guía oficial de residuos';
  static const String abrirGuiaActivo = 'Guía oficial de residuos y fundas';

  static const String buscarResiduoLabel = 'Buscar residuo';
  static const String buscarResiduoHint =
      'Ej. cáscaras, botella plástica, pilas';
  static const String filtroGuiaTodas = 'Todas';
  static const String busquedasFrecuentesTitulo = 'Búsquedas rápidas';
  static const List<String> busquedasRapidasGuia = <String>[
    'Cáscaras',
    'Botella',
    'Cartón',
    'Pilas',
    'Aceite',
  ];
  static const String residuosSiVanTitulo = 'Sí va en esta funda';
  static const String residuosNoVanTitulo = 'No va en esta funda';
  static const String indicacionesOficialesTitulo = 'Indicaciones';
  static const String manejoEspecialTitulo =
      'Manejo especial (no en fundas domiciliarias)';
  static const String manejoEspecialBadge = 'Manejo especial';
  static const String manejoEspecialAviso =
      'No depositar en fundas domiciliarias; requiere manejo especial.';
  static const String categoriaNoConfirmadaAviso =
      'Pendiente de confirmación municipal: aún no se muestran instrucciones para esta categoría.';
  static const String contextualNoConfirmadaBanner =
      'Esta categoría aún está pendiente de confirmación municipal.';

  static String contextualFundaSinGuia(String nombreFunda) =>
      'Aún no hay guía detallada confirmada para «$nombreFunda».';

  static String busquedaResiduoSinConfirmacion(String consulta) =>
      'No encontramos una clasificación confirmada para «$consulta».';

  static const String busquedaResiduoSinConfirmacionDetalle =
      'Para evitar errores o mezclas, no asignamos fundas sin confirmación oficial.';
  static const String explorarCategorias = 'Ver categorías por funda';
  static const String cargandoGuia = 'Cargando guía oficial de residuos…';
  static const String guiaCatalogoVacio =
      'Todavía no hay reglas de clasificación registradas en la guía municipal.';
  static const String guiaSinConexionSinDatos =
      'No tienes conexión y aún no hay guía de residuos guardada en tu teléfono.';
  static const String guiaErrorTiempoAgotado =
      'La consulta de la guía está tardando demasiado. Revisa tu conexión e intenta de nuevo.';
  static const String guiaErrorServicio =
      'No pudimos consultar la guía de residuos en este momento.';
  static const String badgeFundaTactilHint =
      'Toca dos veces para ver qué residuos van en esta funda';

  static String guiaCategoriaSemantics({
    required String nombre,
    required String estado,
    required bool expandida,
  }) {
    final String accion = expandida ? 'ocultar' : 'ver';
    final String estadoExp = expandida ? 'Expandida' : 'Contraída';
    return '$nombre, $estado. $estadoExp. Toca dos veces para $accion detalle';
  }

  // --- Textos de recordatorios locales configurables (004) ---

  static const String recordatoriosTitulo = 'Recordatorios locales';
  static const String tarjetaResumenRecordatoriosTitulo =
      'Recordatorios locales';
  static const String configurarRecordatorios = 'Configurar recordatorios';
  static const String gestionarRecordatorios = 'Gestionar recordatorios';
  static const String verDetalleRecordatorios = 'Ver detalle';

  static const String recordatoriosCargando =
      'Verificando horarios y recordatorios de tu barrio…';
  static const String recordatoriosSinBarrioTitulo = 'Sin barrio activo';
  static const String recordatoriosSinBarrioDetalle =
      'Elige primero tu barrio en Loja para configurar recordatorios antes de la recolección.';
  static const String recordatoriosBarrioNoVerificableDetalle =
      'No pudimos verificar tu barrio en este momento. Tus recordatorios anteriores se conservan hasta comprobar cambios.';

  static const String recordatoriosSinHorariosTitulo =
      'Sin horarios programables';
  static const String recordatoriosPermisoNoConcedidoTitulo =
      'Permiso no concedido';
  static const String recordatoriosPermisoNoConcedidoDetalle =
      'Tus alertas NO están programadas ni activas en segundo plano porque falta el permiso de notificaciones.';
  static const String recordatoriosPermisoPermanenteDetalle =
      'El permiso de notificaciones está bloqueado en tu teléfono. Tus alertas NO están activas en segundo plano; puedes habilitarlo desde los ajustes del sistema.';

  static const String recordatoriosWebNoSoportadoTitulo =
      'Notificaciones no disponibles en este navegador';
  static const String recordatoriosWebNoSoportadoDetalle =
      'Este navegador no admite la API de notificaciones o bloqueó el permiso. Puedes usar la guía visual de preparación aquí abajo o usar la app Android/iOS para alertas en segundo plano.';
  static const String recordatoriosWebPermisoBloqueadoDetalle =
      'Bloqueaste los avisos para este sitio en tu navegador. Habilítalos desde el ícono de candado/ajustes junto a la barra de direcciones y vuelve a intentar.';
  static const String recordatoriosWebAlcanceNota =
      'En navegador web los avisos se disparan mientras esta pestaña permanezca abierta. Para alertas con la app cerrada usa Android o iOS.';
  static const String enviarNotificacionPruebaWeb =
      'Enviar notificación de prueba';
  static const String notificacionPruebaWebEnviada =
      'Notificación enviada en tu navegador.';
  static const String resumenSemanalVisualTitulo = 'Resumen de la semana';
  static const String enCursoAhora = 'En curso ahora';

  static const String recordatoriosSinConfigurarTitulo =
      'Sin recordatorios configurados';
  static const String recordatoriosSinConfigurarDetalle =
      'Todavía no tienes recordatorios activos para este barrio. Elige con cuánta anticipación te avisamos.';
  static const String recordatoriosActivosTitulo = 'Recordatorios activos';
  static const String recordatoriosPausadosTitulo = 'Recordatorios pausados';
  static const String recordatoriosErrorDispositivoTitulo =
      'No pudimos completar el cambio en el teléfono';

  static String recordatoriosPausadosDetalle(String etiquetaAnticipacion) =>
      'Conservamos tu anticipación elegida ($etiquetaAnticipacion), pero no recibirás avisos hasta reanudar.';

  static const String recordatoriosNotaEstimacion =
      'Horario estimado (referencial): estas alertas se calculan sobre una estimación referencial y nunca garantizan la hora exacta de paso del camión recolector.';
  static const String recordatoriosTurnosIncluidosTitulo =
      'Turnos incluidos en tus avisos';
  static const String recordatoriosAvisoCruceMedianoche =
      'Se avisa la noche anterior para la recolección del día siguiente.';
  static const String recordatoriosAdvertenciaDatosDetalle =
      'Estos recordatorios usan los últimos datos confirmados disponibles y pueden haber cambiado.';

  static String recordatoriosTurnosExcluidos(int cantidad) => cantidad == 1
      ? 'Se excluyó 1 turno sin ventana horaria o funda confirmada (no inventamos horas).'
      : 'Se excluyeron $cantidad turnos sin ventana horaria o funda confirmada (no inventamos horas).';

  static const String recordatoriosAnticipacionTitulo =
      '¿Con cuánta anticipación te avisamos?';
  static const String recordatoriosAnticipacionSubtitulo =
      'Aplica a todos los turnos confirmados de tu barrio activo en hora local de Loja.';
  static const String anticipacion15Min = '15 minutos antes';
  static const String anticipacion30Min = '30 minutos antes';
  static const String anticipacion1Hora = '1 hora antes';
  static const String anticipacion2Horas = '2 horas antes';
  static const String anticipacionSugeridaBadge = 'Sugerida';

  static const String activarRecordatorios = 'Activar recordatorios';
  static const String pausarRecordatorios = 'Pausar recordatorios';
  static const String reanudarRecordatorios = 'Reanudar recordatorios';
  static const String reprogramarRecordatorios = 'Reprogramar';
  static const String cancelarRecordatoriosDefinitivo =
      'Cancelar definitivamente';
  static const String abrirAjustesSistema = 'Abrir ajustes del sistema';
  static const String intentarActivarPermiso = 'Intentar activar permiso';

  static const String permisoJustInTimeTitulo = 'Activar avisos en tu teléfono';
  static const String permisoJustInTimeMensaje =
      'EcoRuta Loja te enviará recordatorios locales antes de la hora estimada de recolección en tu barrio. No necesitas crear cuenta, iniciar sesión ni activar tu ubicación (GPS).';
  static const String permisoJustInTimeAhoraNo = 'Ahora no';
  static const String permisoJustInTimeContinuar = 'Continuar';

  static const String alternativaVisualTitulo =
      'Guía visual de preparación (sin alertas en segundo plano)';
  static const String alternativaVisualSubtitulo =
      'Mientras no actives el permiso, usa esta hora referencial dentro de la aplicación para alistar tu funda:';

  static String recordatoriosActualizadosBarrio(String nombreBarrio) =>
      'Recordatorios actualizados para $nombreBarrio.';
  static const String recordatoriosActualizadosHorario =
      'Tus recordatorios se actualizaron con el horario más reciente del barrio.';

  static const String recordatoriosMotivoSinPublicar =
      'Este barrio aún no tiene un calendario publicado; no es posible programar avisos.';
  static const String recordatoriosMotivoBarrioNoConfirmado =
      'El barrio está pendiente de confirmación municipal; no programamos alertas hasta confirmar.';
  static const String recordatoriosMotivoBarrioIncompleto =
      'La ficha del barrio está incompleta; no es posible programar alertas.';
  static const String recordatoriosMotivoHorarioNoConfirmado =
      'El horario de este barrio está pendiente de confirmación municipal; no programamos alertas sin respaldo.';
  static const String recordatoriosMotivoHorarioIncompleto =
      'El horario carece de fuente, fecha de actualización o datos esenciales; no inventamos horas.';
  static const String recordatoriosMotivoSinTurnosConVentana =
      'Ningún turno de este barrio tiene ventana horaria estimada y funda confirmada para programar avisos.';
  static const String recordatoriosMotivoSinConexionSinDatos =
      'No tienes conexión y aún no hay horarios guardados para programar recordatorios en este barrio.';
  static const String recordatoriosMotivoErrorHorario =
      'No pudimos verificar los horarios del barrio en este momento.';

  static String recordatoriosErrorDispositivoDetalle(String accion) =>
      'No pudimos $accion tus recordatorios en este teléfono. No afirmamos cambios hasta completarlo.';

  static const String notificacionCanalId = 'ecoruta_recordatorios_recoleccion';
  static const String notificacionCanalNombre = 'Recordatorios de recolección';
  static const String notificacionCanalDescripcion =
      'Avisos locales previos a la ventana horaria estimada de recolección en tu barrio de Loja.';

  static String notificacionTitulo({
    required String nombreBarrio,
    required bool cruzaMedianoche,
  }) =>
      cruzaMedianoche
          ? 'Mañana recolección en $nombreBarrio'
          : 'Recolección pronto en $nombreBarrio';

  static String notificacionCuerpo({
    required String nombreFunda,
    required String horaInicio,
    required String horaFin,
    required bool datosConAdvertencia,
  }) {
    final String base =
        'Prepara tu $nombreFunda. Ventana horaria estimada (referencial): $horaInicio – $horaFin.';
    if (datosConAdvertencia) {
      return '$base Datos guardados/vencidos: verifica si hubo cambios.';
    }
    return base;
  }

  static String proximoAvisoLabel(String textoFechaHora) =>
      'Próximo aviso: $textoFechaHora';

  static String horaPreparacionVisualLabel(String textoFechaHora) =>
      'Prepara tu funda desde: $textoFechaHora';

  // --- Textos de estado del recorrido y modo simulación (005) ---

  static const String recorridoTitulo = 'Estado del recorrido';
  static const String tarjetaResumenRecorridoTitulo = 'Estado del recorrido';
  static const String verEstadoRecorrido = 'Ver estado del recorrido';
  static const String abrirRecorridoSinBarrio = 'Consultar recorrido';
  static const String modoEstadoReal = 'Estado actual';
  static const String modoSimulacionDemo = 'Simulación (Demo)';
  static const String abrirSimulacionDemo = 'Ver simulación (Demo)';
  static const String progresoEtapasTitulo = 'Progreso del servicio';

  static const String recorridoCargando = 'Consultando estado del recorrido…';
  static const String recorridoSinBarrioTitulo = 'Sin barrio activo';
  static const String recorridoSinBarrioDetalle =
      'Elige tu barrio en Loja para consultar el estado oficial del camión recolector. Si deseas explorar cómo funciona, puedes abrir el modo Simulación (Demo).';
  static const String recorridoBarrioNoVerificableDetalle =
      'No pudimos verificar tu barrio en este momento. Puedes reintentar o abrir el modo Simulación (Demo) sin afectar tus datos.';
  static const String recorridoSinSeguimientoTitulo =
      'Sin seguimiento en tiempo real publicado';
  static const String recorridoSinSeguimientoDetalle =
      'El Municipio de Loja aún no ha publicado seguimiento en vivo del camión recolector para este barrio. No inventamos ni simulamos posiciones reales.';
  static const String recorridoSinConexionSinDatos =
      'No tienes conexión y aún no hay un estado del recorrido guardado para tu barrio.';
  static const String recorridoErrorTiempoAgotado =
      'La consulta del recorrido está tardando demasiado. Revisa tu conexión e intenta de nuevo.';
  static const String recorridoErrorServicio =
      'No pudimos consultar el estado del recorrido en este momento.';

  static const String estadoProximoAIniciar = 'Próximo a iniciar recorrido';
  static const String estadoEnRecorrido = 'Camión recolector en recorrido';
  static const String estadoCompletado = 'Recorrido del turno completado';
  static const String estadoConNovedad = 'Con novedad operativa reportada';
  static const String estadoOperativoNoConfirmado =
      'Estado operativo pendiente de confirmación o incompleto';

  static String tramoPublicadoLabel(String tramo) => 'Tramo publicado: $tramo';
  static const String tramoNoPublicado = 'Tramo actual no publicado';

  static String horaPasoEstimadaRango(String inicio, String? fin) => fin == null
      ? 'Hora estimada de paso: $inicio'
      : 'Ventana estimada de paso: $inicio – $fin';

  static const String horaPasoEstimadaNoPublicada =
      'Hora estimada de paso no publicada';
  static const String notaEstimacionRecorrido =
      'Estimación referencial: la hora aproximada de paso puede variar por tráfico, clima u operación municipal y nunca es una garantía.';
  static const String fundaApoyoCalendarioTitulo =
      'Referencia del calendario de tu barrio';
  static const String fundaApoyoNoConfirmadaAviso =
      'El calendario semanal de este barrio está incompleto o pendiente de confirmación municipal; no usamos sus datos como confirmación oficial.';

  static const String simulacionEtiquetaPersistente =
      'Simulación · Demo · Dato de ejemplo';
  static const String simulacionAvisoAislamiento =
      'Ejemplo educativo aislado en tu teléfono. No representa seguimiento GPS en vivo, no usa tu ubicación, no altera tu barrio ni tus recordatorios y no envía notificaciones del sistema operativo.';
  static const String simulacionSectorEjemplo =
      'Sector de ejemplo — Loja (Dato ficticio)';
  static const String simulacionEstadoListo = 'Simulación lista para iniciar';
  static const String simulacionEstadoEnCurso = 'Simulación en curso';
  static const String simulacionEstadoPausada = 'Simulación pausada';
  static const String simulacionEstadoCompletada = 'Simulación completada';
  static const String simulacionIniciar = 'Iniciar simulación';
  static const String simulacionPausar = 'Pausar';
  static const String simulacionReanudar = 'Reanudar';
  static const String simulacionReiniciar = 'Reiniciar';
  static const String simulacionPasoAnterior = 'Paso anterior';
  static const String simulacionSiguientePaso = 'Siguiente paso';

  static String simulacionPasoDeTotal(int paso, int total) =>
      'Dato de ejemplo · Paso $paso de $total';

  static String simulacionResumenLiveRegion({
    required String estadoTexto,
    required int paso,
    required int total,
    required String tituloEtapa,
  }) =>
      'Simulación, dato de ejemplo. $estadoTexto. Paso $paso de $total: $tituloEtapa.';
}
