import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../application/recordatorios_controller.dart';
import '../../domain/estado_permiso_notificacion.dart';
import '../../domain/estado_recordatorios.dart';
import '../../domain/turno_programable.dart';
import 'tarjeta_proximo_aviso.dart';

class TarjetaResumenRecordatorios extends ConsumerWidget {
  const TarjetaResumenRecordatorios({
    super.key,
    required this.onAbrirRecordatorios,
  });

  final VoidCallback onAbrirRecordatorios;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<EstadoRecordatorios> estadoAsync =
        ref.watch(recordatoriosControllerProvider);

    final EstadoRecordatorios estado =
        estadoAsync.valueOrNull ?? const RecordatoriosCargando();

    final _ResumenVisual visual = _resolverVisual(estado);
    final ThemeData tema = Theme.of(context);

    return Semantics(
      container: true,
      child: Container(
        key: const Key('tarjeta_resumen_recordatorios'),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: visual.colorFondo,
          border: Border.all(color: visual.colorBorde),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(visual.icono, color: visual.colorTexto),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        TextosEs.tarjetaResumenRecordatoriosTitulo,
                        style: tema.textTheme.titleMedium?.copyWith(
                          color: visual.colorTexto,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        visual.subtitulo,
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: visual.colorTexto,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (visual.detalle != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                visual.detalle!,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: visual.colorTexto,
                ),
              ),
            ],
            if (visual.advertencia != null) ...<Widget>[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.info_outline,
                    size: 18,
                    color: visual.colorTexto,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      visual.advertencia!,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: visual.colorTexto,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('boton_abrir_recordatorios'),
                onPressed: onAbrirRecordatorios,
                icon: const Icon(Icons.tune),
                label: Text(visual.textoBoton),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _ResumenVisual _resolverVisual(EstadoRecordatorios estado) {
    switch (estado) {
      case RecordatoriosCargando():
        return const _ResumenVisual(
          icono: Icons.hourglass_top,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          subtitulo: TextosEs.recordatoriosCargando,
          textoBoton: TextosEs.verDetalleRecordatorios,
        );
      case RecordatoriosSinBarrioActivo(:final MotivoSinBarrio motivo):
        return _ResumenVisual(
          icono: Icons.location_city_outlined,
          colorTexto: ColoresEstado.ambarAvisoTexto,
          colorFondo: ColoresEstado.ambarAvisoFondo,
          colorBorde: ColoresEstado.ambarAvisoBorde,
          subtitulo: TextosEs.recordatoriosSinBarrioTitulo,
          detalle: motivo == MotivoSinBarrio.noVerificable
              ? TextosEs.recordatoriosBarrioNoVerificableDetalle
              : TextosEs.recordatoriosSinBarrioDetalle,
          textoBoton: TextosEs.verDetalleRecordatorios,
        );
      case RecordatoriosSinHorariosProgramables(
          :final MotivoSinHorariosProgramables motivo
        ):
        return _ResumenVisual(
          icono: Icons.event_busy_outlined,
          colorTexto: ColoresEstado.ambarAvisoTexto,
          colorFondo: ColoresEstado.ambarAvisoFondo,
          colorBorde: ColoresEstado.ambarAvisoBorde,
          subtitulo: TextosEs.recordatoriosSinHorariosTitulo,
          detalle: _descripcionMotivoSinHorarios(motivo),
          textoBoton: TextosEs.verDetalleRecordatorios,
        );
      case RecordatoriosPermisoNoConcedido(
          :final EstadoPermisoNotificacion permiso
        ):
        final bool esWeb =
            permiso == EstadoPermisoNotificacion.noSoportadoPlataforma;
        return _ResumenVisual(
          icono: Icons.notifications_off_outlined,
          colorTexto: ColoresEstado.ambarOscuroTexto,
          colorFondo: ColoresEstado.ambarOscuroFondo,
          colorBorde: ColoresEstado.ambarOscuroBorde,
          subtitulo: esWeb
              ? TextosEs.recordatoriosWebNoSoportadoTitulo
              : TextosEs.recordatoriosPermisoNoConcedidoTitulo,
          detalle: esWeb
              ? TextosEs.recordatoriosWebNoSoportadoDetalle
              : TextosEs.recordatoriosPermisoNoConcedidoDetalle,
          textoBoton: TextosEs.gestionarRecordatorios,
        );
      case RecordatoriosSinConfigurar(:final advertencia):
        return _ResumenVisual(
          icono: Icons.notifications_none_outlined,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          subtitulo: TextosEs.recordatoriosSinConfigurarTitulo,
          detalle: TextosEs.recordatoriosSinConfigurarDetalle,
          advertencia: _textoAdvertenciaResumen(advertencia),
          textoBoton: TextosEs.configurarRecordatorios,
        );
      case RecordatoriosActivos(
          :final anticipacion,
          :final proximoAviso,
          :final advertencia,
        ):
        return _ResumenVisual(
          icono: Icons.notifications_active,
          colorTexto: ColoresEstado.verdeConfirmadoTexto,
          colorFondo: ColoresEstado.verdeConfirmadoFondo,
          colorBorde: ColoresEstado.verdeConfirmadoBorde,
          subtitulo:
              '${TextosEs.recordatoriosActivosTitulo} · ${anticipacion.etiqueta}',
          detalle:
              '${TextosEs.proximoAvisoLabel(formatearDiaYHoraAviso(proximoAviso))} (${proximoAviso.nombreFunda})',
          advertencia: _textoAdvertenciaResumen(advertencia),
          textoBoton: TextosEs.gestionarRecordatorios,
        );
      case RecordatoriosPausados(:final anticipacion, :final advertencia):
        return _ResumenVisual(
          icono: Icons.pause_circle_outline,
          colorTexto: ColoresEstado.ambarAvisoTexto,
          colorFondo: ColoresEstado.ambarAvisoFondo,
          colorBorde: ColoresEstado.ambarAvisoBorde,
          subtitulo: TextosEs.recordatoriosPausadosTitulo,
          detalle: TextosEs.recordatoriosPausadosDetalle(anticipacion.etiqueta),
          advertencia: _textoAdvertenciaResumen(advertencia),
          textoBoton: TextosEs.gestionarRecordatorios,
        );
      case RecordatoriosErrorDispositivo(:final detalle):
        return _ResumenVisual(
          icono: Icons.error_outline,
          colorTexto: ColoresEstado.rojoErrorTexto,
          colorFondo: ColoresEstado.rojoErrorFondo,
          colorBorde: ColoresEstado.rojoErrorBorde,
          subtitulo: TextosEs.recordatoriosErrorDispositivoTitulo,
          detalle: detalle,
          textoBoton: TextosEs.reintentar,
        );
    }
  }

  String? _textoAdvertenciaResumen(AdvertenciaDatosRecordatorio advertencia) {
    if (advertencia.desdeCache && advertencia.horarioVencido) {
      return '${TextosEs.indicadorCache} · ${TextosEs.indicadorVencido}';
    }
    if (advertencia.desdeCache) {
      return TextosEs.indicadorCache;
    }
    if (advertencia.horarioVencido || advertencia.barrioVencido) {
      return TextosEs.indicadorVencido;
    }
    if (advertencia.cantidadTurnosExcluidos > 0) {
      return TextosEs.indicadorIncompleto;
    }
    return null;
  }

  String _descripcionMotivoSinHorarios(MotivoSinHorariosProgramables motivo) {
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

class _ResumenVisual {
  const _ResumenVisual({
    required this.icono,
    required this.colorTexto,
    required this.colorFondo,
    required this.colorBorde,
    required this.subtitulo,
    required this.textoBoton,
    this.detalle,
    this.advertencia,
  });

  final IconData icono;
  final Color colorTexto;
  final Color colorFondo;
  final Color colorBorde;
  final String subtitulo;
  final String textoBoton;
  final String? detalle;
  final String? advertencia;
}
