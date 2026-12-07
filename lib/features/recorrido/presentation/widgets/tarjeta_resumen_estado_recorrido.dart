import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../../barrios/domain/fiabilidad.dart';
import '../../../barrios/domain/origen_dato.dart';
import '../../../barrios/presentation/widgets/indicador_estado_dato.dart';
import '../../application/recorrido_oficial_controller.dart';
import '../../domain/consulta_estado_recorrido.dart';
import '../../domain/estado_recorrido_oficial.dart';

class TarjetaResumenEstadoRecorrido extends ConsumerWidget {
  const TarjetaResumenEstadoRecorrido({
    super.key,
    required this.onAbrirRecorrido,
  });

  final VoidCallback onAbrirRecorrido;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<EstadoConsultaRecorrido> estadoAsync =
        ref.watch(recorridoOficialControllerProvider);

    final EstadoConsultaRecorrido estado =
        estadoAsync.valueOrNull ?? const RecorridoCargando();
    final _ResumenRecorridoVisual visual = _resolverVisual(estado);
    final ThemeData tema = Theme.of(context);

    return Semantics(
      container: true,
      child: Container(
        key: const Key('tarjeta_resumen_estado_recorrido'),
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
                        TextosEs.tarjetaResumenRecorridoTitulo,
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
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('boton_abrir_estado_recorrido'),
                onPressed: onAbrirRecorrido,
                icon: const Icon(Icons.local_shipping_outlined),
                label: Text(visual.textoBoton),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _ResumenRecorridoVisual _resolverVisual(EstadoConsultaRecorrido estado) {
    switch (estado) {
      case RecorridoCargando():
        return const _ResumenRecorridoVisual(
          icono: Icons.hourglass_top,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          subtitulo: TextosEs.recorridoCargando,
          textoBoton: TextosEs.verEstadoRecorrido,
        );
      case RecorridoSinBarrioActivo(:final MotivoSinBarrioRecorrido motivo):
        return _ResumenRecorridoVisual(
          icono: Icons.location_city_outlined,
          colorTexto: ColoresEstado.ambarAvisoTexto,
          colorFondo: ColoresEstado.ambarAvisoFondo,
          colorBorde: ColoresEstado.ambarAvisoBorde,
          subtitulo: TextosEs.recorridoSinBarrioTitulo,
          detalle: motivo == MotivoSinBarrioRecorrido.noVerificable
              ? TextosEs.recorridoBarrioNoVerificableDetalle
              : TextosEs.recorridoSinBarrioDetalle,
          textoBoton: TextosEs.abrirRecorridoSinBarrio,
        );
      case RecorridoSinSeguimientoPublicado(
          :final OrigenDato? origenPublicacion,
          :final Fiabilidad? fiabilidadPublicacion,
        ):
        final String? avisoExtra = _resumenMetadatosSinSeguimiento(
            origenPublicacion, fiabilidadPublicacion);
        return _ResumenRecorridoVisual(
          icono: Icons.route_outlined,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          subtitulo: TextosEs.recorridoSinSeguimientoTitulo,
          detalle: avisoExtra ?? TextosEs.recorridoSinSeguimientoDetalle,
          textoBoton: TextosEs.verEstadoRecorrido,
        );
      case RecorridoSinConexionSinDatos():
        return const _ResumenRecorridoVisual(
          icono: Icons.wifi_off,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          subtitulo: TextosEs.recorridoSinConexionSinDatos,
          textoBoton: TextosEs.verEstadoRecorrido,
        );
      case RecorridoError(:final bool mensajeServicioAgotado):
        return _ResumenRecorridoVisual(
          icono: mensajeServicioAgotado ? Icons.schedule : Icons.error_outline,
          colorTexto: ColoresEstado.rojoErrorTexto,
          colorFondo: ColoresEstado.rojoErrorFondo,
          colorBorde: ColoresEstado.rojoErrorBorde,
          subtitulo: mensajeServicioAgotado
              ? TextosEs.recorridoErrorTiempoAgotado
              : TextosEs.recorridoErrorServicio,
          textoBoton: TextosEs.verEstadoRecorrido,
        );
      case RecorridoPublicadoDisponible(
          :final PublicacionRecorridoVerificada publicacion
        ):
        final String resumenProcedencia = resumenEstadoDatos(
          fiabilidad: publicacion.fiabilidad,
          origen: publicacion.origen,
        );
        final bool confiableParaMostrarEstado =
            publicacion.fiabilidad == Fiabilidad.vigente ||
                publicacion.fiabilidad == Fiabilidad.vencido;
        final String tituloEstado = confiableParaMostrarEstado
            ? _etiquetaOperativa(publicacion.datos.estadoOperativo)
            : TextosEs.estadoOperativoNoConfirmado;

        return _ResumenRecorridoVisual(
          icono: _iconoPorFiabilidad(publicacion.fiabilidad),
          colorTexto: _colorTextoPorFiabilidad(publicacion.fiabilidad),
          colorFondo: _colorFondoPorFiabilidad(publicacion.fiabilidad),
          colorBorde: _colorBordePorFiabilidad(publicacion.fiabilidad),
          subtitulo: tituloEstado,
          detalle: resumenProcedencia,
          textoBoton: TextosEs.verEstadoRecorrido,
        );
    }
  }

  String? _resumenMetadatosSinSeguimiento(
    OrigenDato? origen,
    Fiabilidad? fiabilidad,
  ) {
    if (origen == null && fiabilidad == null) {
      return null;
    }
    if (origen != null && fiabilidad != null) {
      return '${TextosEs.recorridoSinSeguimientoDetalle} (${resumenEstadoDatos(fiabilidad: fiabilidad, origen: origen)})';
    }
    if (origen == OrigenDato.cache) {
      return '${TextosEs.recorridoSinSeguimientoDetalle} (${TextosEs.indicadorCache})';
    }
    return null;
  }

  String _etiquetaOperativa(EstadoOperativoRecorrido? estado) {
    return switch (estado) {
      EstadoOperativoRecorrido.proximoAIniciar =>
        TextosEs.estadoProximoAIniciar,
      EstadoOperativoRecorrido.enRecorrido => TextosEs.estadoEnRecorrido,
      EstadoOperativoRecorrido.completado => TextosEs.estadoCompletado,
      EstadoOperativoRecorrido.conNovedad => TextosEs.estadoConNovedad,
      EstadoOperativoRecorrido.sinSeguimientoEnVivo =>
        TextosEs.recorridoSinSeguimientoTitulo,
      null => TextosEs.estadoOperativoNoConfirmado,
    };
  }

  IconData _iconoPorFiabilidad(Fiabilidad fiabilidad) {
    return switch (fiabilidad) {
      Fiabilidad.vigente => Icons.local_shipping,
      Fiabilidad.vencido => Icons.history,
      Fiabilidad.noConfirmado => Icons.help_outline,
      Fiabilidad.incompleto => Icons.report_problem,
    };
  }

  Color _colorTextoPorFiabilidad(Fiabilidad fiabilidad) {
    return switch (fiabilidad) {
      Fiabilidad.vigente => ColoresEstado.verdeConfirmadoTexto,
      Fiabilidad.vencido ||
      Fiabilidad.noConfirmado =>
        ColoresEstado.ambarAvisoTexto,
      Fiabilidad.incompleto => ColoresEstado.ambarOscuroTexto,
    };
  }

  Color _colorFondoPorFiabilidad(Fiabilidad fiabilidad) {
    return switch (fiabilidad) {
      Fiabilidad.vigente => ColoresEstado.verdeConfirmadoFondo,
      Fiabilidad.vencido ||
      Fiabilidad.noConfirmado =>
        ColoresEstado.ambarAvisoFondo,
      Fiabilidad.incompleto => ColoresEstado.ambarOscuroFondo,
    };
  }

  Color _colorBordePorFiabilidad(Fiabilidad fiabilidad) {
    return switch (fiabilidad) {
      Fiabilidad.vigente => ColoresEstado.verdeConfirmadoBorde,
      Fiabilidad.vencido ||
      Fiabilidad.noConfirmado =>
        ColoresEstado.ambarAvisoBorde,
      Fiabilidad.incompleto => ColoresEstado.ambarOscuroBorde,
    };
  }
}

class _ResumenRecorridoVisual {
  const _ResumenRecorridoVisual({
    required this.icono,
    required this.colorTexto,
    required this.colorFondo,
    required this.colorBorde,
    required this.subtitulo,
    required this.textoBoton,
    this.detalle,
  });

  final IconData icono;
  final Color colorTexto;
  final Color colorFondo;
  final Color colorBorde;
  final String subtitulo;
  final String textoBoton;
  final String? detalle;
}
