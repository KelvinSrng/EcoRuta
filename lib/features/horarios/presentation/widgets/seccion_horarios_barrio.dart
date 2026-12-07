import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app.dart';
import '../../../../core/fecha/formato_fecha.dart';
import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../../barrios/application/providers.dart';
import '../../../barrios/domain/estado_consulta_barrio.dart';
import '../../../barrios/domain/fiabilidad.dart';
import '../../../barrios/domain/origen_dato.dart';
import '../../../barrios/presentation/widgets/estado_pantalla.dart';
import '../../../barrios/presentation/widgets/indicador_estado_dato.dart';
import '../../../guia_residuos/domain/filtro_guia_inicial.dart';
import '../../application/horario_barrio_controller.dart';
import '../../domain/estado_horario_barrio.dart';
import '../../domain/horario_consultado.dart';
import 'lista_turnos_semanales.dart';
import 'tarjeta_proxima_recoleccion.dart';

class SeccionHorariosBarrio extends ConsumerWidget {
  const SeccionHorariosBarrio({
    super.key,
    required this.onCambiarBarrio,
  });

  final VoidCallback onCambiarBarrio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<EstadoHorarioBarrio> horarioAsync =
        ref.watch(horarioBarrioControllerProvider);

    Future<void> reintentar() =>
        ref.read(horarioBarrioControllerProvider.notifier).reintentar();

    if (horarioAsync.isLoading && !horarioAsync.hasValue) {
      return const EstadoPantalla(
        key: Key('estado_horarios_cargando'),
        icono: Icons.hourglass_top,
        mensaje: TextosEs.cargandoHorarios,
        colorTexto: ColoresEstado.grisCacheTexto,
        colorFondo: ColoresEstado.grisCacheFondo,
        colorBorde: ColoresEstado.grisCacheBorde,
        cargando: true,
      );
    }

    if (horarioAsync.hasError) {
      return EstadoPantalla(
        key: const Key('estado_horarios_error'),
        icono: Icons.error_outline,
        mensaje: TextosEs.horarioErrorServicio,
        colorTexto: ColoresEstado.rojoErrorTexto,
        colorFondo: ColoresEstado.rojoErrorFondo,
        colorBorde: ColoresEstado.rojoErrorBorde,
        textoAccionPrimaria: TextosEs.reintentar,
        onAccionPrimaria: reintentar,
      );
    }

    final EstadoHorarioBarrio estado =
        horarioAsync.valueOrNull ?? const HorarioCargando();

    switch (estado) {
      case HorarioCargando():
        return const EstadoPantalla(
          key: Key('estado_horarios_cargando'),
          icono: Icons.hourglass_top,
          mensaje: TextosEs.cargandoHorarios,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          cargando: true,
        );
      case HorarioSinPublicar():
        return EstadoPantalla(
          key: const Key('estado_horarios_sin_publicar'),
          icono: Icons.event_busy_outlined,
          mensaje: TextosEs.horarioSinPublicar,
          colorTexto: ColoresEstado.ambarAvisoTexto,
          colorFondo: ColoresEstado.ambarAvisoFondo,
          colorBorde: ColoresEstado.ambarAvisoBorde,
          textoAccionPrimaria: TextosEs.reintentar,
          onAccionPrimaria: reintentar,
          textoAccionSecundaria: TextosEs.cambiarBarrio,
          onAccionSecundaria: onCambiarBarrio,
        );
      case HorarioSinConexionSinDatos():
        return EstadoPantalla(
          key: const Key('estado_horarios_sin_conexion'),
          icono: Icons.wifi_off,
          mensaje: TextosEs.horarioSinConexionSinDatos,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          textoAccionPrimaria: TextosEs.reintentar,
          onAccionPrimaria: reintentar,
        );
      case HorarioError(:final TipoError tipo):
        return EstadoPantalla(
          key: const Key('estado_horarios_error'),
          icono: tipo == TipoError.tiempoAgotado
              ? Icons.schedule
              : Icons.error_outline,
          mensaje: tipo == TipoError.tiempoAgotado
              ? TextosEs.horarioErrorTiempoAgotado
              : TextosEs.horarioErrorServicio,
          colorTexto: ColoresEstado.rojoErrorTexto,
          colorFondo: ColoresEstado.rojoErrorFondo,
          colorBorde: ColoresEstado.rojoErrorBorde,
          textoAccionPrimaria: TextosEs.reintentar,
          onAccionPrimaria: reintentar,
        );
      case HorarioDisponible(:final HorarioConsultado horario):
        return _VistaHorariosDisponibles(
          horarioConsultado: horario,
          ahoraUtc: ref.watch(relojProvider).ahora().toUtc(),
          onReintentar: reintentar,
        );
    }
  }
}

class _VistaHorariosDisponibles extends StatelessWidget {
  const _VistaHorariosDisponibles({
    required this.horarioConsultado,
    required this.ahoraUtc,
    required this.onReintentar,
  });

  final HorarioConsultado horarioConsultado;
  final DateTime ahoraUtc;
  final VoidCallback onReintentar;

  void _abrirGuiaFunda(
    BuildContext context,
    String? claveColorFunda,
    String nombreFunda,
  ) {
    Navigator.of(context).pushNamed(
      EcoRutaApp.rutaGuiaResiduos,
      arguments: FiltroGuiaInicial(
        claveColorFunda: claveColorFunda,
        nombreFunda: nombreFunda,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? fuente = horarioConsultado.horario.fuente?.trim();
    final DateTime? actualizadoEl = horarioConsultado.horario.actualizadoEl;
    final bool mostrarReintentar =
        horarioConsultado.origen == OrigenDato.cache ||
            horarioConsultado.fiabilidad == Fiabilidad.vencido;

    return Column(
      key: const Key('seccion_horarios_disponibles'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (horarioConsultado.proxima != null) ...<Widget>[
          TarjetaProximaRecoleccion(
            proxima: horarioConsultado.proxima!,
            ahoraUtc: ahoraUtc,
            onConsultarFunda: (String? clave, String nombre) =>
                _abrirGuiaFunda(context, clave, nombre),
          ),
          const SizedBox(height: 16),
        ],
        ListaTurnosSemanales(
          turnos: horarioConsultado.turnosOrdenados,
          onConsultarFunda: (String? clave, String nombre) =>
              _abrirGuiaFunda(context, clave, nombre),
        ),
        const SizedBox(height: 16),
        Card(
          key: const Key('trazabilidad_horarios'),
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                IndicadorEstadoDato(
                  fiabilidad: horarioConsultado.fiabilidad,
                  origen: horarioConsultado.origen,
                  anunciarCambios: true,
                ),
                if (fuente != null && fuente.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    TextosEs.fuenteLabel(fuente),
                    key: const Key('texto_fuente_horarios'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                if (actualizadoEl != null) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    TextosEs.actualizadoLabel(formatearFechaEs(actualizadoEl)),
                    key: const Key('texto_actualizado_horarios'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                if (mostrarReintentar) ...<Widget>[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('boton_reintentar_horarios'),
                    onPressed: onReintentar,
                    icon: const Icon(Icons.refresh),
                    label: const Text(TextosEs.reintentar),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
