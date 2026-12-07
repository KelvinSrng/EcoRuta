import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../../horarios/presentation/widgets/badge_funda.dart';
import '../../application/simulacion_recorrido_controller.dart';
import '../../domain/simulacion_recorrido.dart';

class VistaSimulacionDemo extends ConsumerWidget {
  const VistaSimulacionDemo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final EstadoSimulacionRecorrido estado =
        ref.watch(simulacionRecorridoControllerProvider);
    final SimulacionRecorridoController controller =
        ref.read(simulacionRecorridoControllerProvider.notifier);
    final ThemeData tema = Theme.of(context);
    final EtapaSimulacionRecorrido etapa = estado.etapaActual;

    final String textoEstadoReproduccion =
        _textoEstado(estado.estadoReproduccion);
    final IconData iconoEstadoReproduccion =
        _iconoEstado(estado.estadoReproduccion);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          container: true,
          child: Container(
            key: const Key('banner_persistente_simulacion'),
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ColoresEstado.ambarAvisoFondo,
              border:
                  Border.all(color: ColoresEstado.ambarAvisoBorde, width: 1.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(
                      Icons.science_outlined,
                      color: ColoresEstado.ambarAvisoTexto,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        estado.etiquetaPersistente,
                        style: tema.textTheme.titleSmall?.copyWith(
                          color: ColoresEstado.ambarAvisoTexto,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  estado.avisoAislamiento,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: ColoresEstado.ambarAvisoTexto,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          container: true,
          liveRegion: true,
          label: TextosEs.simulacionResumenLiveRegion(
            estadoTexto: textoEstadoReproduccion,
            paso: etapa.numeroPaso,
            total: etapa.totalPasos,
            tituloEtapa: etapa.tituloEtapa,
          ),
          excludeSemantics: true,
          child: Container(
            key: const Key('resumen_live_simulacion'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: ColoresEstado.grisCacheFondo,
              border: Border.all(color: ColoresEstado.grisCacheBorde),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  iconoEstadoReproduccion,
                  color: ColoresEstado.grisCacheTexto,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        textoEstadoReproduccion,
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: ColoresEstado.grisCacheTexto,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        TextosEs.simulacionPasoDeTotal(
                          etapa.numeroPaso,
                          etapa.totalPasos,
                        ),
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: ColoresEstado.grisCacheTexto,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          key: const Key('progreso_simulacion_demo'),
          value: etapa.numeroPaso / etapa.totalPasos,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 12),
        Card(
          key: const Key('tarjeta_etapa_simulacion'),
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.local_shipping_outlined,
                      size: 20,
                      color: ColoresEstado.ambarAvisoTexto,
                    ),
                    Text(
                      estado.sectorEjemplo,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: ColoresEstado.ambarAvisoTexto,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  etapa.tituloEtapa,
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  etapa.descripcionCiudadana,
                  style: tema.textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  etapa.horaIlustrativaEjemplo,
                  style: tema.textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                BadgeFunda(
                  nombreFunda: etapa.nombreFundaEjemplo,
                  claveColorFunda: etapa.claveColorFundaEjemplo,
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ColoresEstado.ambarAvisoFondo,
                    border: Border.all(color: ColoresEstado.ambarAvisoBorde),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.info_outline,
                        size: 18,
                        color: ColoresEstado.ambarAvisoTexto,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          etapa.mensajeVisualEjemplo,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: ColoresEstado.ambarAvisoTexto,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('boton_simulacion_principal'),
            onPressed: switch (estado.estadoReproduccion) {
              EstadoReproduccionSimulacion.listo => controller.iniciar,
              EstadoReproduccionSimulacion.enCurso => controller.pausar,
              EstadoReproduccionSimulacion.pausado => controller.reanudar,
              EstadoReproduccionSimulacion.completado => controller.iniciar,
            },
            icon: Icon(
              estado.estadoReproduccion == EstadoReproduccionSimulacion.enCurso
                  ? Icons.pause
                  : Icons.play_arrow,
            ),
            label: Text(
              switch (estado.estadoReproduccion) {
                EstadoReproduccionSimulacion.listo =>
                  TextosEs.simulacionIniciar,
                EstadoReproduccionSimulacion.enCurso =>
                  TextosEs.simulacionPausar,
                EstadoReproduccionSimulacion.pausado =>
                  TextosEs.simulacionReanudar,
                EstadoReproduccionSimulacion.completado =>
                  TextosEs.simulacionIniciar,
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('boton_simulacion_reiniciar'),
            onPressed: controller.reiniciar,
            icon: const Icon(Icons.restart_alt),
            label: const Text(TextosEs.simulacionReiniciar),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            OutlinedButton.icon(
              key: const Key('boton_simulacion_paso_anterior'),
              onPressed:
                  estado.puedeRetroceder ? controller.retrocederPaso : null,
              icon: const Icon(Icons.arrow_back),
              label: const Text(TextosEs.simulacionPasoAnterior),
            ),
            OutlinedButton.icon(
              key: const Key('boton_simulacion_siguiente_paso'),
              onPressed: estado.puedeAvanzar ? controller.avanzarPaso : null,
              icon: const Icon(Icons.arrow_forward),
              label: const Text(TextosEs.simulacionSiguientePaso),
            ),
          ],
        ),
      ],
    );
  }

  String _textoEstado(EstadoReproduccionSimulacion estado) {
    return switch (estado) {
      EstadoReproduccionSimulacion.listo => TextosEs.simulacionEstadoListo,
      EstadoReproduccionSimulacion.enCurso => TextosEs.simulacionEstadoEnCurso,
      EstadoReproduccionSimulacion.pausado => TextosEs.simulacionEstadoPausada,
      EstadoReproduccionSimulacion.completado =>
        TextosEs.simulacionEstadoCompletada,
    };
  }

  IconData _iconoEstado(EstadoReproduccionSimulacion estado) {
    return switch (estado) {
      EstadoReproduccionSimulacion.listo => Icons.play_circle_outline,
      EstadoReproduccionSimulacion.enCurso => Icons.directions_bus_filled,
      EstadoReproduccionSimulacion.pausado => Icons.pause_circle_outline,
      EstadoReproduccionSimulacion.completado => Icons.flag_outlined,
    };
  }
}
