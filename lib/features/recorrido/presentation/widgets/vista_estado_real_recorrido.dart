import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/fecha/formato_fecha.dart';
import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../../barrios/domain/fiabilidad.dart';
import '../../../barrios/domain/origen_dato.dart';
import '../../../barrios/presentation/widgets/estado_pantalla.dart';
import '../../../barrios/presentation/widgets/indicador_estado_dato.dart';
import '../../../horarios/domain/horario_consultado.dart';
import '../../../horarios/domain/proxima_recoleccion.dart';
import '../../../horarios/presentation/widgets/badge_funda.dart';
import '../../application/recorrido_oficial_controller.dart';
import '../../domain/consulta_estado_recorrido.dart';
import '../../domain/estado_recorrido_oficial.dart';

class VistaEstadoRealRecorrido extends ConsumerWidget {
  const VistaEstadoRealRecorrido({
    super.key,
    required this.onCambiarAModoDemo,
    required this.onIrASeleccionBarrio,
  });

  final VoidCallback onCambiarAModoDemo;
  final VoidCallback onIrASeleccionBarrio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<EstadoConsultaRecorrido> estadoAsync =
        ref.watch(recorridoOficialControllerProvider);

    Future<void> reintentar() =>
        ref.read(recorridoOficialControllerProvider.notifier).reintentar();

    if (estadoAsync.isLoading && !estadoAsync.hasValue) {
      return const EstadoPantalla(
        key: Key('estado_recorrido_cargando'),
        icono: Icons.hourglass_top,
        mensaje: TextosEs.recorridoCargando,
        colorTexto: ColoresEstado.grisCacheTexto,
        colorFondo: ColoresEstado.grisCacheFondo,
        colorBorde: ColoresEstado.grisCacheBorde,
        cargando: true,
      );
    }

    if (estadoAsync.hasError) {
      return _VistaErrorConDemo(
        key: const Key('estado_recorrido_error'),
        tiempoAgotado: false,
        onReintentar: reintentar,
        onCambiarAModoDemo: onCambiarAModoDemo,
      );
    }

    final EstadoConsultaRecorrido estado =
        estadoAsync.valueOrNull ?? const RecorridoCargando();

    switch (estado) {
      case RecorridoCargando():
        return const EstadoPantalla(
          key: Key('estado_recorrido_cargando'),
          icono: Icons.hourglass_top,
          mensaje: TextosEs.recorridoCargando,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          cargando: true,
        );
      case RecorridoSinBarrioActivo(
          :final MotivoSinBarrioRecorrido motivo,
          :final String? nombreRespaldo,
        ):
        final String titulo = motivo == MotivoSinBarrioRecorrido.yaNoVigente
            ? TextosEs.barrioYaNoVigenteTitulo
            : TextosEs.recorridoSinBarrioTitulo;
        final String mensaje = switch (motivo) {
          MotivoSinBarrioRecorrido.sinSeleccion =>
            TextosEs.recorridoSinBarrioDetalle,
          MotivoSinBarrioRecorrido.yaNoVigente =>
            '${TextosEs.barrioYaNoVigenteSubtitulo(nombreRespaldo ?? 'Tu barrio')} ${TextosEs.recorridoSinBarrioDetalle}',
          MotivoSinBarrioRecorrido.noVerificable =>
            TextosEs.recorridoBarrioNoVerificableDetalle,
        };
        final String textoAccion =
            motivo == MotivoSinBarrioRecorrido.yaNoVigente
                ? TextosEs.elegirOtroBarrio
                : TextosEs.elegirBarrio;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            EstadoPantalla(
              key: const Key('estado_recorrido_sin_barrio'),
              icono: Icons.location_city_outlined,
              titulo: titulo,
              mensaje: mensaje,
              colorTexto: ColoresEstado.ambarAvisoTexto,
              colorFondo: ColoresEstado.ambarAvisoFondo,
              colorBorde: ColoresEstado.ambarAvisoBorde,
              textoAccionPrimaria: textoAccion,
              onAccionPrimaria: onIrASeleccionBarrio,
              textoAccionSecundaria: TextosEs.abrirSimulacionDemo,
              onAccionSecundaria: onCambiarAModoDemo,
            ),
          ],
        );
      case RecorridoSinSeguimientoPublicado(
          :final String nombreBarrio,
          :final OrigenDato? origenPublicacion,
          :final Fiabilidad? fiabilidadPublicacion,
          :final String? fuentePublicacion,
          :final DateTime? actualizadoElPublicacion,
          :final HorarioConsultado? horarioApoyo,
        ):
        return _VistaSinSeguimientoPublicado(
          nombreBarrio: nombreBarrio,
          origenPublicacion: origenPublicacion,
          fiabilidadPublicacion: fiabilidadPublicacion,
          fuentePublicacion: fuentePublicacion,
          actualizadoElPublicacion: actualizadoElPublicacion,
          horarioApoyo: horarioApoyo,
          onReintentar: reintentar,
          onCambiarAModoDemo: onCambiarAModoDemo,
        );
      case RecorridoSinConexionSinDatos(:final HorarioConsultado? horarioApoyo):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            EstadoPantalla(
              key: const Key('estado_recorrido_sin_conexion'),
              icono: Icons.wifi_off,
              mensaje: TextosEs.recorridoSinConexionSinDatos,
              colorTexto: ColoresEstado.grisCacheTexto,
              colorFondo: ColoresEstado.grisCacheFondo,
              colorBorde: ColoresEstado.grisCacheBorde,
              textoAccionPrimaria: TextosEs.reintentar,
              onAccionPrimaria: reintentar,
              textoAccionSecundaria: TextosEs.abrirSimulacionDemo,
              onAccionSecundaria: onCambiarAModoDemo,
            ),
            if (horarioApoyo != null) ...<Widget>[
              const SizedBox(height: 12),
              _TarjetaApoyoHorario002(horarioApoyo: horarioApoyo),
            ],
          ],
        );
      case RecorridoError(
          :final bool mensajeServicioAgotado,
          :final HorarioConsultado? horarioApoyo,
        ):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _VistaErrorConDemo(
              key: const Key('estado_recorrido_error'),
              tiempoAgotado: mensajeServicioAgotado,
              onReintentar: reintentar,
              onCambiarAModoDemo: onCambiarAModoDemo,
            ),
            if (horarioApoyo != null) ...<Widget>[
              const SizedBox(height: 12),
              _TarjetaApoyoHorario002(horarioApoyo: horarioApoyo),
            ],
          ],
        );
      case RecorridoPublicadoDisponible(
          :final PublicacionRecorridoVerificada publicacion,
          :final String nombreBarrio,
          :final HorarioConsultado? horarioApoyo,
        ):
        return _VistaPublicacionDisponible(
          publicacion: publicacion,
          nombreBarrio: nombreBarrio,
          horarioApoyo: horarioApoyo,
          onReintentar: reintentar,
        );
    }
  }
}

class _VistaErrorConDemo extends StatelessWidget {
  const _VistaErrorConDemo({
    super.key,
    required this.tiempoAgotado,
    required this.onReintentar,
    required this.onCambiarAModoDemo,
  });

  final bool tiempoAgotado;
  final VoidCallback onReintentar;
  final VoidCallback onCambiarAModoDemo;

  @override
  Widget build(BuildContext context) {
    return EstadoPantalla(
      icono: tiempoAgotado ? Icons.schedule : Icons.error_outline,
      mensaje: tiempoAgotado
          ? TextosEs.recorridoErrorTiempoAgotado
          : TextosEs.recorridoErrorServicio,
      colorTexto: ColoresEstado.rojoErrorTexto,
      colorFondo: ColoresEstado.rojoErrorFondo,
      colorBorde: ColoresEstado.rojoErrorBorde,
      textoAccionPrimaria: TextosEs.reintentar,
      onAccionPrimaria: onReintentar,
      textoAccionSecundaria: TextosEs.abrirSimulacionDemo,
      onAccionSecundaria: onCambiarAModoDemo,
    );
  }
}

class _VistaSinSeguimientoPublicado extends StatelessWidget {
  const _VistaSinSeguimientoPublicado({
    required this.nombreBarrio,
    required this.origenPublicacion,
    required this.fiabilidadPublicacion,
    required this.fuentePublicacion,
    required this.actualizadoElPublicacion,
    required this.horarioApoyo,
    required this.onReintentar,
    required this.onCambiarAModoDemo,
  });

  final String nombreBarrio;
  final OrigenDato? origenPublicacion;
  final Fiabilidad? fiabilidadPublicacion;
  final String? fuentePublicacion;
  final DateTime? actualizadoElPublicacion;
  final HorarioConsultado? horarioApoyo;
  final VoidCallback onReintentar;
  final VoidCallback onCambiarAModoDemo;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final String? fuenteLimpia = fuentePublicacion?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          nombreBarrio,
          key: const Key('titulo_barrio_recorrido'),
          style: tema.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (origenPublicacion != null &&
            fiabilidadPublicacion != null) ...<Widget>[
          IndicadorEstadoDato(
            fiabilidad: fiabilidadPublicacion!,
            origen: origenPublicacion!,
            anunciarCambios: true,
          ),
          const SizedBox(height: 12),
        ],
        Semantics(
          container: true,
          child: Container(
            key: const Key('estado_recorrido_sin_seguimiento'),
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColoresEstado.grisCacheFondo,
              border: Border.all(color: ColoresEstado.grisCacheBorde),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(
                      Icons.route_outlined,
                      color: ColoresEstado.grisCacheTexto,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        TextosEs.recorridoSinSeguimientoTitulo,
                        style: tema.textTheme.titleMedium?.copyWith(
                          color: ColoresEstado.grisCacheTexto,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  TextosEs.recorridoSinSeguimientoDetalle,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: ColoresEstado.grisCacheTexto,
                  ),
                ),
                if (fuenteLimpia != null &&
                    fuenteLimpia.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    TextosEs.fuenteLabel(fuenteLimpia),
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: ColoresEstado.grisCacheTexto,
                    ),
                  ),
                ],
                if (actualizadoElPublicacion != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    TextosEs.actualizadoLabel(
                      formatearFechaHoraLojaEs(actualizadoElPublicacion!),
                    ),
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: ColoresEstado.grisCacheTexto,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    OutlinedButton.icon(
                      key: const Key('boton_reintentar_recorrido'),
                      onPressed: onReintentar,
                      icon: const Icon(Icons.refresh),
                      label: const Text(TextosEs.reintentar),
                    ),
                    FilledButton.icon(
                      key: const Key('boton_abrir_demo_desde_real'),
                      onPressed: onCambiarAModoDemo,
                      icon: const Icon(Icons.science_outlined),
                      label: const Text(TextosEs.abrirSimulacionDemo),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (horarioApoyo != null) ...<Widget>[
          const SizedBox(height: 12),
          _TarjetaApoyoHorario002(horarioApoyo: horarioApoyo!),
        ],
      ],
    );
  }
}

class _VistaPublicacionDisponible extends StatelessWidget {
  const _VistaPublicacionDisponible({
    required this.publicacion,
    required this.nombreBarrio,
    required this.horarioApoyo,
    required this.onReintentar,
  });

  final PublicacionRecorridoVerificada publicacion;
  final String nombreBarrio;
  final HorarioConsultado? horarioApoyo;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final EstadoRecorridoOficial datos = publicacion.datos;
    final Fiabilidad fiabilidad = publicacion.fiabilidad;
    final bool puedeMostrarOperativo =
        fiabilidad == Fiabilidad.vigente || fiabilidad == Fiabilidad.vencido;

    final _EstiloOperativo estilo = puedeMostrarOperativo
        ? _resolverEstiloOperativo(datos.estadoOperativo)
        : const _EstiloOperativo(
            icono: Icons.help_outline,
            titulo: TextosEs.estadoOperativoNoConfirmado,
            colorTexto: ColoresEstado.ambarOscuroTexto,
            colorFondo: ColoresEstado.ambarOscuroFondo,
            colorBorde: ColoresEstado.ambarOscuroBorde,
          );

    final String? tramo = datos.tramoActual?.trim();
    final String? fuente = datos.fuente?.trim();
    final DateTime? actualizadoEl = datos.actualizadoEl;
    final EstimacionPasoCamion? estimacion = datos.estimacionPaso;

    final String? nombreFundaReporte = datos.nombreFunda?.trim();
    final bool reporteTieneFunda =
        nombreFundaReporte != null && nombreFundaReporte.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          nombreBarrio,
          key: const Key('titulo_barrio_recorrido'),
          style: tema.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        IndicadorEstadoDato(
          fiabilidad: fiabilidad,
          origen: publicacion.origen,
          anunciarCambios: true,
        ),
        const SizedBox(height: 12),
        Semantics(
          container: true,
          child: Container(
            key: const Key('tarjeta_estado_oficial_recorrido'),
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: estilo.colorFondo,
              border: Border.all(color: estilo.colorBorde),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(estilo.icono, color: estilo.colorTexto),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        estilo.titulo,
                        style: tema.textTheme.titleMedium?.copyWith(
                          color: estilo.colorTexto,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (puedeMostrarOperativo) ...<Widget>[
                  _LineaProgresoRecorrido(
                    estadoOperativo: datos.estadoOperativo,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    (tramo != null && tramo.isNotEmpty)
                        ? TextosEs.tramoPublicadoLabel(tramo)
                        : TextosEs.tramoNoPublicado,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: estilo.colorTexto,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (reporteTieneFunda) ...<Widget>[
                    BadgeFunda(
                      nombreFunda: nombreFundaReporte,
                      claveColorFunda: datos.claveColorFunda,
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (estimacion != null) ...<Widget>[
                    Text(
                      TextosEs.horaPasoEstimadaRango(
                        estimacion.horaEstimadaInicio.formatear(),
                        estimacion.horaEstimadaFin?.formatear(),
                      ),
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: estilo.colorTexto,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (estimacion.notaReferencial != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        estimacion.notaReferencial!,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: estilo.colorTexto,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      TextosEs.notaEstimacionRecorrido,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: estilo.colorTexto,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ] else ...<Widget>[
                    Text(
                      TextosEs.horaPasoEstimadaNoPublicada,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: estilo.colorTexto,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                ],
                if (fuente != null && fuente.isNotEmpty) ...<Widget>[
                  Text(
                    TextosEs.fuenteLabel(fuente),
                    key: const Key('texto_fuente_recorrido'),
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: estilo.colorTexto,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                if (actualizadoEl != null) ...<Widget>[
                  Text(
                    TextosEs.actualizadoLabel(
                      formatearFechaHoraLojaEs(actualizadoEl),
                    ),
                    key: const Key('texto_actualizado_recorrido'),
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: estilo.colorTexto,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('boton_reintentar_recorrido'),
                    onPressed: onReintentar,
                    icon: const Icon(Icons.refresh),
                    label: const Text(TextosEs.reintentar),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (horarioApoyo != null) ...<Widget>[
          const SizedBox(height: 12),
          _TarjetaApoyoHorario002(horarioApoyo: horarioApoyo!),
        ],
      ],
    );
  }

  _EstiloOperativo _resolverEstiloOperativo(EstadoOperativoRecorrido? estado) {
    return switch (estado) {
      EstadoOperativoRecorrido.proximoAIniciar => const _EstiloOperativo(
          icono: Icons.departure_board,
          titulo: TextosEs.estadoProximoAIniciar,
          colorTexto: ColoresEstado.verdeConfirmadoTexto,
          colorFondo: ColoresEstado.verdeConfirmadoFondo,
          colorBorde: ColoresEstado.verdeConfirmadoBorde,
        ),
      EstadoOperativoRecorrido.enRecorrido => const _EstiloOperativo(
          icono: Icons.local_shipping,
          titulo: TextosEs.estadoEnRecorrido,
          colorTexto: ColoresEstado.verdeConfirmadoTexto,
          colorFondo: ColoresEstado.verdeConfirmadoFondo,
          colorBorde: ColoresEstado.verdeConfirmadoBorde,
        ),
      EstadoOperativoRecorrido.completado => const _EstiloOperativo(
          icono: Icons.check_circle_outline,
          titulo: TextosEs.estadoCompletado,
          colorTexto: ColoresEstado.verdeConfirmadoTexto,
          colorFondo: ColoresEstado.verdeConfirmadoFondo,
          colorBorde: ColoresEstado.verdeConfirmadoBorde,
        ),
      EstadoOperativoRecorrido.conNovedad => const _EstiloOperativo(
          icono: Icons.warning_amber_rounded,
          titulo: TextosEs.estadoConNovedad,
          colorTexto: ColoresEstado.ambarOscuroTexto,
          colorFondo: ColoresEstado.ambarOscuroFondo,
          colorBorde: ColoresEstado.ambarOscuroBorde,
        ),
      EstadoOperativoRecorrido.sinSeguimientoEnVivo => const _EstiloOperativo(
          icono: Icons.route_outlined,
          titulo: TextosEs.recorridoSinSeguimientoTitulo,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
        ),
      null => const _EstiloOperativo(
          icono: Icons.help_outline,
          titulo: TextosEs.estadoOperativoNoConfirmado,
          colorTexto: ColoresEstado.ambarOscuroTexto,
          colorFondo: ColoresEstado.ambarOscuroFondo,
          colorBorde: ColoresEstado.ambarOscuroBorde,
        ),
    };
  }
}

class _TarjetaApoyoHorario002 extends StatelessWidget {
  const _TarjetaApoyoHorario002({required this.horarioApoyo});

  final HorarioConsultado horarioApoyo;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final bool confiable = horarioApoyo.fiabilidad == Fiabilidad.vigente ||
        horarioApoyo.fiabilidad == Fiabilidad.vencido;
    final ProximaRecoleccion? proxima = horarioApoyo.proxima;

    return Card(
      key: const Key('tarjeta_apoyo_calendario_002'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              TextosEs.fundaApoyoCalendarioTitulo,
              style: tema.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            IndicadorEstadoDato(
              fiabilidad: horarioApoyo.fiabilidad,
              origen: horarioApoyo.origen,
            ),
            const SizedBox(height: 8),
            if (!confiable || proxima == null) ...<Widget>[
              Text(
                TextosEs.fundaApoyoNoConfirmadaAviso,
                style: tema.textTheme.bodySmall,
              ),
            ] else ...<Widget>[
              Text(
                '${TextosEs.proximaRecoleccionTitulo}: ${proxima.etiquetaDia}',
                style: tema.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              BadgeFunda(
                nombreFunda: proxima.turno.nombreFunda,
                claveColorFunda: proxima.turno.claveColorFunda,
              ),
              const SizedBox(height: 6),
              if (proxima.turno.horaInicioEstimada != null &&
                  proxima.turno.horaFinEstimada != null)
                Text(
                  TextosEs.horarioEstimadoRango(
                    proxima.turno.horaInicioEstimada!.formatear(),
                    proxima.turno.horaFinEstimada!.formatear(),
                  ),
                  style: tema.textTheme.bodySmall,
                )
              else
                Text(
                  TextosEs.horarioEstimadoNoDisponible,
                  style: tema.textTheme.bodySmall,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LineaProgresoRecorrido extends StatelessWidget {
  const _LineaProgresoRecorrido({required this.estadoOperativo});

  final EstadoOperativoRecorrido? estadoOperativo;

  @override
  Widget build(BuildContext context) {
    final int indiceActivo = switch (estadoOperativo) {
      EstadoOperativoRecorrido.proximoAIniciar => 0,
      EstadoOperativoRecorrido.enRecorrido => 1,
      EstadoOperativoRecorrido.completado => 2,
      EstadoOperativoRecorrido.conNovedad => 1,
      EstadoOperativoRecorrido.sinSeguimientoEnVivo => -1,
      null => -1,
    };
    if (indiceActivo < 0) {
      return const SizedBox.shrink();
    }
    final bool conNovedad =
        estadoOperativo == EstadoOperativoRecorrido.conNovedad;
    const List<String> etapas = <String>[
      'Por iniciar',
      'En ruta',
      'Completado',
    ];

    return Container(
      key: const Key('linea_progreso_recorrido'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: conNovedad
              ? ColoresEstado.ambarOscuroBorde
              : ColoresEstado.verdeConfirmadoBorde,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            TextosEs.progresoEtapasTitulo,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (int i = 0; i < etapas.length; i++)
                _PasoProgresoChip(
                  titulo: etapas[i],
                  completado: !conNovedad && i < indiceActivo,
                  actual: i == indiceActivo,
                  conNovedad: conNovedad && i == indiceActivo,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PasoProgresoChip extends StatelessWidget {
  const _PasoProgresoChip({
    required this.titulo,
    required this.completado,
    required this.actual,
    required this.conNovedad,
  });

  final String titulo;
  final bool completado;
  final bool actual;
  final bool conNovedad;

  @override
  Widget build(BuildContext context) {
    final Color fondo;
    final Color borde;
    final Color texto;
    final IconData icono;

    if (conNovedad) {
      fondo = ColoresEstado.ambarOscuroFondo;
      borde = ColoresEstado.ambarOscuroBorde;
      texto = ColoresEstado.ambarOscuroTexto;
      icono = Icons.warning_amber_rounded;
    } else if (actual || completado) {
      fondo = ColoresEstado.verdeConfirmadoFondo;
      borde = ColoresEstado.verdeConfirmadoBorde;
      texto = ColoresEstado.verdeConfirmadoTexto;
      icono = completado ? Icons.check_circle : Icons.radio_button_checked;
    } else {
      fondo = ColoresMarca.fondoLienzo;
      borde = ColoresMarca.bordeTarjeta;
      texto = ColoresMarca.textoSecundario;
      icono = Icons.circle_outlined;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borde),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icono, size: 15, color: texto),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              titulo,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: texto,
                    fontWeight: (actual || completado)
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EstiloOperativo {
  const _EstiloOperativo({
    required this.icono,
    required this.titulo,
    required this.colorTexto,
    required this.colorFondo,
    required this.colorBorde,
  });

  final IconData icono;
  final String titulo;
  final Color colorTexto;
  final Color colorFondo;
  final Color colorBorde;
}
