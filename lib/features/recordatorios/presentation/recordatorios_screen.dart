import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app.dart';
import '../../../core/fecha/formato_fecha.dart';
import '../../../core/tema/tema_app.dart';
import '../../../core/textos/textos_es.dart';
import '../../../core/widgets/contenedor_responsivo.dart';
import '../../barrios/presentation/widgets/estado_pantalla.dart';
import '../../horarios/presentation/widgets/badge_funda.dart';
import '../application/recordatorios_controller.dart';
import '../data/notificaciones_web_interop.dart';
import '../domain/anticipacion_recordatorio.dart';
import '../domain/estado_permiso_notificacion.dart';
import '../domain/estado_recordatorios.dart';
import '../domain/turno_programable.dart';
import 'widgets/dialogo_permiso_just_in_time.dart';
import 'widgets/selector_anticipacion.dart';
import 'widgets/tarjeta_alternativa_visual.dart';
import 'widgets/tarjeta_proximo_aviso.dart';

class RecordatoriosScreen extends ConsumerStatefulWidget {
  const RecordatoriosScreen({super.key});

  @override
  ConsumerState<RecordatoriosScreen> createState() =>
      _RecordatoriosScreenState();
}

class _RecordatoriosScreenState extends ConsumerState<RecordatoriosScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref
          .read(recordatoriosControllerProvider.notifier)
          .revalidarEstadoYPermiso();
    }
  }

  Future<bool> _solicitarExplicacionPermiso() async {
    if (!mounted) {
      return false;
    }
    return DialogoPermisoJustInTime.mostrar(context);
  }

  void _abrirSeleccionBarrio() {
    Navigator.of(context).pushNamed(EcoRutaApp.rutaSeleccionBarrio);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<EstadoRecordatorios> estadoAsync =
        ref.watch(recordatoriosControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(TextosEs.recordatoriosTitulo),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContenedorResponsivo(
            child: _construirContenido(context, estadoAsync),
          ),
        ),
      ),
    );
  }

  Widget _construirContenido(
    BuildContext context,
    AsyncValue<EstadoRecordatorios> estadoAsync,
  ) {
    final RecordatoriosController controller =
        ref.read(recordatoriosControllerProvider.notifier);

    if (estadoAsync.isLoading && !estadoAsync.hasValue) {
      return const EstadoPantalla(
        key: Key('estado_recordatorios_cargando'),
        icono: Icons.hourglass_top,
        mensaje: TextosEs.recordatoriosCargando,
        colorTexto: ColoresEstado.grisCacheTexto,
        colorFondo: ColoresEstado.grisCacheFondo,
        colorBorde: ColoresEstado.grisCacheBorde,
        cargando: true,
      );
    }

    if (estadoAsync.hasError) {
      return EstadoPantalla(
        key: const Key('estado_recordatorios_error_carga'),
        icono: Icons.error_outline,
        titulo: TextosEs.recordatoriosErrorDispositivoTitulo,
        mensaje: TextosEs.recordatoriosMotivoErrorHorario,
        colorTexto: ColoresEstado.rojoErrorTexto,
        colorFondo: ColoresEstado.rojoErrorFondo,
        colorBorde: ColoresEstado.rojoErrorBorde,
        textoAccionPrimaria: TextosEs.reintentar,
        onAccionPrimaria: controller.revalidarEstadoYPermiso,
      );
    }

    final EstadoRecordatorios estado =
        estadoAsync.valueOrNull ?? const RecordatoriosCargando();

    switch (estado) {
      case RecordatoriosCargando(:final String? mensaje):
        return EstadoPantalla(
          key: const Key('estado_recordatorios_cargando'),
          icono: Icons.hourglass_top,
          mensaje: mensaje ?? TextosEs.recordatoriosCargando,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          cargando: true,
        );
      case RecordatoriosSinBarrioActivo(
          :final MotivoSinBarrio motivo,
          :final String? nombreRespaldo,
        ):
        final String mensaje = switch (motivo) {
          MotivoSinBarrio.sinSeleccion =>
            TextosEs.recordatoriosSinBarrioDetalle,
          MotivoSinBarrio.yaNoVigente => nombreRespaldo != null
              ? TextosEs.barrioYaNoVigenteSubtitulo(nombreRespaldo)
              : TextosEs.recordatoriosSinBarrioDetalle,
          MotivoSinBarrio.noVerificable =>
            TextosEs.recordatoriosBarrioNoVerificableDetalle,
        };
        return EstadoPantalla(
          key: const Key('estado_recordatorios_sin_barrio'),
          icono: Icons.location_city_outlined,
          titulo: TextosEs.recordatoriosSinBarrioTitulo,
          mensaje: mensaje,
          colorTexto: ColoresEstado.ambarAvisoTexto,
          colorFondo: ColoresEstado.ambarAvisoFondo,
          colorBorde: ColoresEstado.ambarAvisoBorde,
          textoAccionPrimaria: motivo == MotivoSinBarrio.noVerificable
              ? TextosEs.reintentar
              : TextosEs.elegirBarrio,
          onAccionPrimaria: motivo == MotivoSinBarrio.noVerificable
              ? controller.reintentarActualizacionDatos
              : _abrirSeleccionBarrio,
          textoAccionSecundaria: motivo == MotivoSinBarrio.noVerificable
              ? TextosEs.elegirBarrio
              : null,
          onAccionSecundaria: motivo == MotivoSinBarrio.noVerificable
              ? _abrirSeleccionBarrio
              : null,
        );
      case RecordatoriosSinHorariosProgramables(
          :final barrio,
          :final MotivoSinHorariosProgramables motivo,
          :final String? fuente,
          :final DateTime? actualizadoEl,
        ):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _EncabezadoBarrioRecordatorios(
              nombreBarrio: barrio.barrio.nombreOficial,
            ),
            const SizedBox(height: 12),
            EstadoPantalla(
              key: const Key('estado_recordatorios_sin_horarios'),
              icono: Icons.event_busy_outlined,
              titulo: TextosEs.recordatoriosSinHorariosTitulo,
              mensaje: _textoMotivoSinHorarios(motivo),
              colorTexto: ColoresEstado.ambarAvisoTexto,
              colorFondo: ColoresEstado.ambarAvisoFondo,
              colorBorde: ColoresEstado.ambarAvisoBorde,
              textoAccionPrimaria: TextosEs.reintentar,
              onAccionPrimaria: controller.reintentarActualizacionDatos,
              textoAccionSecundaria: TextosEs.cambiarBarrio,
              onAccionSecundaria: _abrirSeleccionBarrio,
            ),
            if (fuente != null || actualizadoEl != null) ...<Widget>[
              const SizedBox(height: 12),
              _TrazabilidadRecordatorios(
                fuente: fuente,
                actualizadoEl: actualizadoEl,
              ),
            ],
          ],
        );
      case RecordatoriosPermisoNoConcedido(
          :final barrio,
          :final EstadoPermisoNotificacion permiso,
          :final AnticipacionRecordatorio anticipacion,
          :final List<TurnoProgramable> avisosVisuales,
          :final AdvertenciaDatosRecordatorio advertencia,
        ):
        final bool noSoportado =
            permiso == EstadoPermisoNotificacion.noSoportadoPlataforma;
        final bool esPermanente =
            permiso == EstadoPermisoNotificacion.denegadoPermanentemente;
        final bool bloquearEnWeb = kIsWeb && esPermanente;
        final String detallePermiso = noSoportado
            ? TextosEs.recordatoriosWebNoSoportadoDetalle
            : (bloquearEnWeb
                ? TextosEs.recordatoriosWebPermisoBloqueadoDetalle
                : (esPermanente
                    ? TextosEs.recordatoriosPermisoPermanenteDetalle
                    : TextosEs.recordatoriosPermisoNoConcedidoDetalle));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _EncabezadoBarrioRecordatorios(
              nombreBarrio: barrio.barrio.nombreOficial,
            ),
            if (advertencia.requiereAdvertencia) ...<Widget>[
              const SizedBox(height: 12),
              _BannerAdvertenciaDatos(
                advertencia: advertencia,
                onReintentar: controller.reintentarActualizacionDatos,
              ),
            ],
            const SizedBox(height: 12),
            _TarjetaEstadoPrincipal(
              key: const Key('tarjeta_estado_permiso_denegado'),
              icono: noSoportado
                  ? Icons.web_asset_off_outlined
                  : Icons.notifications_off_outlined,
              titulo: noSoportado
                  ? TextosEs.recordatoriosWebNoSoportadoTitulo
                  : TextosEs.recordatoriosPermisoNoConcedidoTitulo,
              detalle: detallePermiso,
              colorTexto: ColoresEstado.ambarOscuroTexto,
              colorFondo: ColoresEstado.ambarOscuroFondo,
              colorBorde: ColoresEstado.ambarOscuroBorde,
              anunciarCambios: true,
            ),
            const SizedBox(height: 16),
            SelectorAnticipacion(
              seleccionada: anticipacion,
              onSeleccionar: controller.seleccionarAnticipacion,
            ),
            const SizedBox(height: 16),
            if (avisosVisuales.isNotEmpty)
              TarjetaAlternativaVisual(proximoTurno: avisosVisuales.first),
            if (!noSoportado && !bloquearEnWeb) ...<Widget>[
              const SizedBox(height: 16),
              if (!kIsWeb) ...<Widget>[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('boton_abrir_ajustes_sistema'),
                    onPressed: controller.abrirAjustesSistema,
                    icon: const Icon(Icons.settings_outlined),
                    label: const Text(TextosEs.abrirAjustesSistema),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('boton_reintentar_permiso'),
                  onPressed: () {
                    if (esPermanente) {
                      controller.revalidarEstadoYPermiso();
                    } else {
                      controller.activarRecordatorios(
                        solicitarExplicacionJustInTime:
                            _solicitarExplicacionPermiso,
                      );
                    }
                  },
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    esPermanente
                        ? TextosEs.reintentar
                        : TextosEs.intentarActivarPermiso,
                  ),
                ),
              ),
            ] else if (bloquearEnWeb) ...<Widget>[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('boton_reintentar_permiso'),
                  onPressed: controller.revalidarEstadoYPermiso,
                  icon: const Icon(Icons.refresh),
                  label: const Text(TextosEs.reintentar),
                ),
              ),
            ],
            const SizedBox(height: 16),
            _TrazabilidadRecordatorios(
              fuente: advertencia.fuenteOficial,
              actualizadoEl: advertencia.actualizadoEl,
            ),
          ],
        );
      case RecordatoriosSinConfigurar(
          :final barrio,
          :final AnticipacionRecordatorio anticipacionSugerida,
          :final List<TurnoProgramable> avisosPreview,
          :final AdvertenciaDatosRecordatorio advertencia,
        ):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _EncabezadoBarrioRecordatorios(
              nombreBarrio: barrio.barrio.nombreOficial,
            ),
            if (advertencia.requiereAdvertencia) ...<Widget>[
              const SizedBox(height: 12),
              _BannerAdvertenciaDatos(
                advertencia: advertencia,
                onReintentar: controller.reintentarActualizacionDatos,
              ),
            ],
            const SizedBox(height: 12),
            const _TarjetaEstadoPrincipal(
              key: Key('tarjeta_estado_sin_configurar'),
              icono: Icons.notifications_none_outlined,
              titulo: TextosEs.recordatoriosSinConfigurarTitulo,
              detalle: TextosEs.recordatoriosSinConfigurarDetalle,
              colorTexto: ColoresEstado.grisCacheTexto,
              colorFondo: ColoresEstado.grisCacheFondo,
              colorBorde: ColoresEstado.grisCacheBorde,
            ),
            const SizedBox(height: 16),
            SelectorAnticipacion(
              seleccionada: anticipacionSugerida,
              onSeleccionar: controller.seleccionarAnticipacion,
            ),
            if (avisosPreview.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              TarjetaProximoAviso(
                turno: avisosPreview.first,
                esActivo: false,
              ),
              const SizedBox(height: 16),
              _ListaTurnosIncluidos(turnos: avisosPreview),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('boton_activar_recordatorios'),
                onPressed: () => controller.activarRecordatorios(
                  solicitarExplicacionJustInTime: _solicitarExplicacionPermiso,
                ),
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text(TextosEs.activarRecordatorios),
              ),
            ),
            const SizedBox(height: 16),
            _TrazabilidadRecordatorios(
              fuente: advertencia.fuenteOficial,
              actualizadoEl: advertencia.actualizadoEl,
            ),
          ],
        );
      case RecordatoriosActivos(
          :final barrio,
          :final AnticipacionRecordatorio anticipacion,
          :final List<TurnoProgramable> avisosProgramados,
          :final TurnoProgramable proximoAviso,
          :final AdvertenciaDatosRecordatorio advertencia,
          :final String? avisoReconciliacion,
        ):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _EncabezadoBarrioRecordatorios(
              nombreBarrio: barrio.barrio.nombreOficial,
            ),
            if (avisoReconciliacion != null) ...<Widget>[
              const SizedBox(height: 12),
              _BannerReconciliacion(mensaje: avisoReconciliacion),
            ],
            if (advertencia.requiereAdvertencia) ...<Widget>[
              const SizedBox(height: 12),
              _BannerAdvertenciaDatos(
                advertencia: advertencia,
                onReintentar: controller.reintentarActualizacionDatos,
              ),
            ],
            const SizedBox(height: 12),
            _TarjetaEstadoPrincipal(
              key: const Key('tarjeta_estado_activos'),
              icono: Icons.notifications_active,
              titulo: TextosEs.recordatoriosActivosTitulo,
              detalle:
                  '${anticipacion.etiqueta} · ${TextosEs.proximoAvisoLabel(formatearDiaYHoraAviso(proximoAviso))}',
              colorTexto: ColoresEstado.verdeConfirmadoTexto,
              colorFondo: ColoresEstado.verdeConfirmadoFondo,
              colorBorde: ColoresEstado.verdeConfirmadoBorde,
              anunciarCambios: true,
            ),
            const SizedBox(height: 16),
            TarjetaProximoAviso(
              turno: proximoAviso,
              esActivo: true,
            ),
            if (kIsWeb) ...<Widget>[
              const SizedBox(height: 12),
              Card(
                key: const Key('tarjeta_alcance_web_recordatorios'),
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.info_outline,
                            size: 18,
                            color: ColoresMarca.verdeEsmeralda,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              TextosEs.recordatoriosWebAlcanceNota,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const Key('boton_prueba_notificacion_web'),
                          onPressed: () {
                            final bool enviada = mostrarNotificacionNavegador(
                              titulo: TextosEs.notificacionTitulo(
                                nombreBarrio: barrio.barrio.nombreOficial,
                                cruzaMedianoche: proximoAviso.cruzaMedianoche,
                              ),
                              cuerpo: TextosEs.notificacionCuerpo(
                                nombreFunda: proximoAviso.nombreFunda,
                                horaInicio:
                                    proximoAviso.horaInicioEstimada.formatear(),
                                horaFin:
                                    proximoAviso.horaFinEstimada.formatear(),
                                datosConAdvertencia:
                                    advertencia.tieneDatosEnCacheOVencidos,
                              ),
                              etiqueta: 'ecoruta-prueba',
                            );
                            if (enviada && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    TextosEs.notificacionPruebaWebEnviada,
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.notifications_outlined),
                          label: const Text(
                            TextosEs.enviarNotificacionPruebaWeb,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SelectorAnticipacion(
              seleccionada: anticipacion,
              onSeleccionar: controller.seleccionarAnticipacion,
            ),
            const SizedBox(height: 16),
            _ListaTurnosIncluidos(turnos: avisosProgramados),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                key: const Key('boton_pausar_recordatorios'),
                onPressed: controller.pausarRecordatorios,
                icon: const Icon(Icons.pause_circle_outline),
                label: const Text(TextosEs.pausarRecordatorios),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('boton_reprogramar_recordatorios'),
                onPressed: () => controller.reprogramarRecordatorios(
                  solicitarExplicacionJustInTime: _solicitarExplicacionPermiso,
                ),
                icon: const Icon(Icons.sync),
                label: const Text(TextosEs.reprogramarRecordatorios),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('boton_cancelar_recordatorios'),
                onPressed: controller.cancelarRecordatorios,
                icon: const Icon(Icons.notifications_off_outlined),
                label: const Text(TextosEs.cancelarRecordatoriosDefinitivo),
              ),
            ),
            const SizedBox(height: 16),
            _TrazabilidadRecordatorios(
              fuente: advertencia.fuenteOficial,
              actualizadoEl: advertencia.actualizadoEl,
            ),
          ],
        );
      case RecordatoriosPausados(
          :final barrio,
          :final AnticipacionRecordatorio anticipacion,
          :final List<TurnoProgramable> avisosPreview,
          :final AdvertenciaDatosRecordatorio advertencia,
          :final String? avisoReconciliacion,
        ):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _EncabezadoBarrioRecordatorios(
              nombreBarrio: barrio.barrio.nombreOficial,
            ),
            if (avisoReconciliacion != null) ...<Widget>[
              const SizedBox(height: 12),
              _BannerReconciliacion(mensaje: avisoReconciliacion),
            ],
            if (advertencia.requiereAdvertencia) ...<Widget>[
              const SizedBox(height: 12),
              _BannerAdvertenciaDatos(
                advertencia: advertencia,
                onReintentar: controller.reintentarActualizacionDatos,
              ),
            ],
            const SizedBox(height: 12),
            _TarjetaEstadoPrincipal(
              key: const Key('tarjeta_estado_pausados'),
              icono: Icons.pause_circle_outline,
              titulo: TextosEs.recordatoriosPausadosTitulo,
              detalle: TextosEs.recordatoriosPausadosDetalle(
                anticipacion.etiqueta,
              ),
              colorTexto: ColoresEstado.ambarAvisoTexto,
              colorFondo: ColoresEstado.ambarAvisoFondo,
              colorBorde: ColoresEstado.ambarAvisoBorde,
              anunciarCambios: true,
            ),
            const SizedBox(height: 16),
            SelectorAnticipacion(
              seleccionada: anticipacion,
              onSeleccionar: controller.seleccionarAnticipacion,
            ),
            if (avisosPreview.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              _ListaTurnosIncluidos(turnos: avisosPreview),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('boton_reanudar_recordatorios'),
                onPressed: () => controller.reanudarRecordatorios(
                  solicitarExplicacionJustInTime: _solicitarExplicacionPermiso,
                ),
                icon: const Icon(Icons.play_arrow),
                label: const Text(TextosEs.reanudarRecordatorios),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('boton_cancelar_recordatorios'),
                onPressed: controller.cancelarRecordatorios,
                icon: const Icon(Icons.notifications_off_outlined),
                label: const Text(TextosEs.cancelarRecordatoriosDefinitivo),
              ),
            ),
            const SizedBox(height: 16),
            _TrazabilidadRecordatorios(
              fuente: advertencia.fuenteOficial,
              actualizadoEl: advertencia.actualizadoEl,
            ),
          ],
        );
      case RecordatoriosErrorDispositivo(
          :final TipoOperacionRecordatorio operacion,
          :final barrio,
        ):
        final String accionTexto = switch (operacion) {
          TipoOperacionRecordatorio.programar => 'programar',
          TipoOperacionRecordatorio.reprogramar => 'reprogramar',
          TipoOperacionRecordatorio.pausar => 'pausar',
          TipoOperacionRecordatorio.cancelar => 'cancelar',
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (barrio != null) ...<Widget>[
              _EncabezadoBarrioRecordatorios(
                nombreBarrio: barrio.barrio.nombreOficial,
              ),
              const SizedBox(height: 12),
            ],
            EstadoPantalla(
              key: const Key('estado_recordatorios_error_dispositivo'),
              icono: Icons.error_outline,
              titulo: TextosEs.recordatoriosErrorDispositivoTitulo,
              mensaje: TextosEs.recordatoriosErrorDispositivoDetalle(
                accionTexto,
              ),
              colorTexto: ColoresEstado.rojoErrorTexto,
              colorFondo: ColoresEstado.rojoErrorFondo,
              colorBorde: ColoresEstado.rojoErrorBorde,
              textoAccionPrimaria: TextosEs.reintentar,
              onAccionPrimaria: () {
                switch (operacion) {
                  case TipoOperacionRecordatorio.programar:
                  case TipoOperacionRecordatorio.reprogramar:
                    controller.reprogramarRecordatorios(
                      solicitarExplicacionJustInTime:
                          _solicitarExplicacionPermiso,
                    );
                  case TipoOperacionRecordatorio.pausar:
                    controller.pausarRecordatorios();
                  case TipoOperacionRecordatorio.cancelar:
                    controller.cancelarRecordatorios();
                }
              },
              textoAccionSecundaria:
                  operacion == TipoOperacionRecordatorio.cancelar
                      ? null
                      : TextosEs.cancelarRecordatoriosDefinitivo,
              onAccionSecundaria:
                  operacion == TipoOperacionRecordatorio.cancelar
                      ? null
                      : controller.cancelarRecordatorios,
            ),
          ],
        );
    }
  }

  String _textoMotivoSinHorarios(MotivoSinHorariosProgramables motivo) {
    return switch (motivo) {
      MotivoSinHorariosProgramables.sinCalendarioPublicado =>
        TextosEs.recordatoriosMotivoSinPublicar,
      MotivoSinHorariosProgramables.barrioNoConfirmado =>
        TextosEs.recordatoriosMotivoBarrioNoConfirmado,
      MotivoSinHorariosProgramables.barrioIncompleto =>
        TextosEs.recordatoriosMotivoBarrioIncompleto,
      MotivoSinHorariosProgramables.horarioNoConfirmado =>
        TextosEs.recordatoriosMotivoHorarioNoConfirmado,
      MotivoSinHorariosProgramables.horarioIncompleto =>
        TextosEs.recordatoriosMotivoHorarioIncompleto,
      MotivoSinHorariosProgramables.sinTurnosConVentana =>
        TextosEs.recordatoriosMotivoSinTurnosConVentana,
      MotivoSinHorariosProgramables.sinConexionSinDatos =>
        TextosEs.recordatoriosMotivoSinConexionSinDatos,
      MotivoSinHorariosProgramables.errorConsultaHorario =>
        TextosEs.recordatoriosMotivoErrorHorario,
    };
  }
}

class _EncabezadoBarrioRecordatorios extends StatelessWidget {
  const _EncabezadoBarrioRecordatorios({required this.nombreBarrio});

  final String nombreBarrio;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          nombreBarrio,
          style: tema.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          TextosEs.recordatoriosNotaEstimacion,
          style: tema.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _TarjetaEstadoPrincipal extends StatelessWidget {
  const _TarjetaEstadoPrincipal({
    super.key,
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.colorTexto,
    required this.colorFondo,
    required this.colorBorde,
    this.anunciarCambios = false,
  });

  final IconData icono;
  final String titulo;
  final String detalle;
  final Color colorTexto;
  final Color colorFondo;
  final Color colorBorde;
  final bool anunciarCambios;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    return Semantics(
      container: true,
      liveRegion: anunciarCambios,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorFondo,
          border: Border.all(color: colorBorde),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icono, color: colorTexto, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    titulo,
                    style: tema.textTheme.titleMedium?.copyWith(
                      color: colorTexto,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detalle,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: colorTexto,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerReconciliacion extends StatelessWidget {
  const _BannerReconciliacion({required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('banner_reconciliacion_recordatorios'),
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ColoresEstado.verdeConfirmadoFondo,
          border: Border.all(color: ColoresEstado.verdeConfirmadoBorde),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(
              Icons.check_circle_outline,
              color: ColoresEstado.verdeConfirmadoTexto,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                mensaje,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ColoresEstado.verdeConfirmadoTexto,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerAdvertenciaDatos extends StatelessWidget {
  const _BannerAdvertenciaDatos({
    required this.advertencia,
    required this.onReintentar,
  });

  final AdvertenciaDatosRecordatorio advertencia;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    final bool esVencidoOIncompleto = advertencia.horarioVencido ||
        advertencia.barrioVencido ||
        advertencia.cantidadTurnosExcluidos > 0;
    final Color colorTexto = esVencidoOIncompleto
        ? ColoresEstado.ambarAvisoTexto
        : ColoresEstado.grisCacheTexto;
    final Color colorFondo = esVencidoOIncompleto
        ? ColoresEstado.ambarAvisoFondo
        : ColoresEstado.grisCacheFondo;
    final Color colorBorde = esVencidoOIncompleto
        ? ColoresEstado.ambarAvisoBorde
        : ColoresEstado.grisCacheBorde;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('banner_advertencia_datos_recordatorios'),
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colorFondo,
          border: Border.all(color: colorBorde),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (advertencia.desdeCache)
              _linea(
                context,
                Icons.cloud_off,
                TextosEs.indicadorCache,
                colorTexto,
              ),
            if (advertencia.horarioVencido || advertencia.barrioVencido)
              _linea(
                context,
                Icons.warning_amber_rounded,
                TextosEs.indicadorVencido,
                colorTexto,
              ),
            if (advertencia.cantidadTurnosExcluidos > 0)
              _linea(
                context,
                Icons.info_outline,
                TextosEs.recordatoriosTurnosExcluidos(
                  advertencia.cantidadTurnosExcluidos,
                ),
                colorTexto,
              ),
            if (advertencia.tieneDatosEnCacheOVencidos) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                TextosEs.recordatoriosAdvertenciaDatosDetalle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorTexto,
                    ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('boton_reintentar_advertencia_recordatorios'),
                onPressed: onReintentar,
                icon: const Icon(Icons.refresh),
                label: const Text(TextosEs.reintentar),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _linea(
    BuildContext context,
    IconData icono,
    String texto,
    Color colorTexto,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icono, size: 18, color: colorTexto),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorTexto,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListaTurnosIncluidos extends StatelessWidget {
  const _ListaTurnosIncluidos({required this.turnos});

  final List<TurnoProgramable> turnos;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              TextosEs.recordatoriosTurnosIncluidosTitulo,
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...turnos.map((TurnoProgramable turno) {
              final String diaRecoleccion =
                  nombreDiaSemana(turno.diaSemanaRecoleccion);
              final String diaAviso = nombreDiaSemana(turno.diaSemanaAviso);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '$diaRecoleccion · ${TextosEs.horarioEstimadoRango(turno.horaInicioEstimada.formatear(), turno.horaFinEstimada.formatear())}',
                      style: tema.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Aviso: $diaAviso ${turno.horaAviso.formatear()}',
                      style: tema.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    BadgeFunda(
                      nombreFunda: turno.nombreFunda,
                      claveColorFunda: turno.claveColorFunda,
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _TrazabilidadRecordatorios extends StatelessWidget {
  const _TrazabilidadRecordatorios({
    required this.fuente,
    required this.actualizadoEl,
  });

  final String? fuente;
  final DateTime? actualizadoEl;

  @override
  Widget build(BuildContext context) {
    final String? fuenteLimpia = fuente?.trim();
    if ((fuenteLimpia == null || fuenteLimpia.isEmpty) &&
        actualizadoEl == null) {
      return const SizedBox.shrink();
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (fuenteLimpia != null && fuenteLimpia.isNotEmpty)
              Text(
                TextosEs.fuenteLabel(fuenteLimpia),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (actualizadoEl != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                TextosEs.actualizadoLabel(formatearFechaEs(actualizadoEl!)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
