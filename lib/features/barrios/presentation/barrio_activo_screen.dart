import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app.dart';
import '../../../core/fecha/formato_fecha.dart';
import '../../../core/tema/tema_app.dart';
import '../../../core/textos/textos_es.dart';
import '../../../core/widgets/contenedor_responsivo.dart';
import '../../horarios/presentation/widgets/seccion_horarios_barrio.dart';
import '../../recorrido/presentation/widgets/tarjeta_resumen_estado_recorrido.dart';
import '../../recordatorios/presentation/widgets/tarjeta_resumen_recordatorios.dart';
import '../application/barrio_activo_controller.dart';
import '../application/catalogo_barrios_controller.dart';
import '../domain/barrio.dart';
import '../domain/barrio_consultado.dart';
import '../domain/estado_barrio_activo.dart';
import '../domain/estado_consulta_barrio.dart';
import '../domain/origen_dato.dart';
import 'widgets/estado_pantalla.dart';
import 'widgets/indicador_estado_dato.dart';

class BarrioActivoScreen extends ConsumerWidget {
  const BarrioActivoScreen({super.key});

  void _abrirSeleccion(BuildContext context) {
    Navigator.of(context).pushNamed(EcoRutaApp.rutaSeleccionBarrio);
  }

  void _abrirGuia(BuildContext context) {
    Navigator.of(context).pushNamed(EcoRutaApp.rutaGuiaResiduos);
  }

  void _abrirRecordatorios(BuildContext context) {
    Navigator.of(context).pushNamed(EcoRutaApp.rutaRecordatorios);
  }

  void _abrirRecorrido(BuildContext context) {
    Navigator.of(context).pushNamed(EcoRutaApp.rutaEstadoRecorrido);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<EstadoBarrioActivo> activoAsync =
        ref.watch(barrioActivoControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(TextosEs.barrioActivoTitulo),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContenedorResponsivo(
            child: _construirCuerpo(context, ref, activoAsync),
          ),
        ),
      ),
    );
  }

  Widget _construirCuerpo(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<EstadoBarrioActivo> activoAsync,
  ) {
    Future<void> reintentar() =>
        ref.read(catalogoBarriosControllerProvider.notifier).reintentar();

    if (activoAsync.isLoading && !activoAsync.hasValue) {
      return EstadoPantalla.cargando();
    }

    if (activoAsync.hasError) {
      return EstadoPantalla.error(
        tipo: TipoError.servicio,
        onReintentar: reintentar,
      );
    }

    final EstadoBarrioActivo estado =
        activoAsync.valueOrNull ?? const BarrioSinSeleccion();

    switch (estado) {
      case BarrioSinSeleccion():
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            EstadoPantalla.funcionesDeshabilitadasSinBarrio(
              onElegirBarrio: () => _abrirSeleccion(context),
            ),
            const SizedBox(height: 12),
            TarjetaResumenRecordatorios(
              onAbrirRecordatorios: () => _abrirRecordatorios(context),
            ),
            const SizedBox(height: 12),
            TarjetaResumenEstadoRecorrido(
              onAbrirRecorrido: () => _abrirRecorrido(context),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('boton_abrir_guia_activo'),
                onPressed: () => _abrirGuia(context),
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text(TextosEs.abrirGuiaActivo),
              ),
            ),
          ],
        );
      case BarrioResolviendo(:final String nombreRespaldo):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              nombreRespaldo,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            EstadoPantalla.cargando(),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const Key('boton_cambiar_barrio'),
              onPressed: () => _abrirSeleccion(context),
              icon: const Icon(Icons.swap_horiz),
              label: const Text(TextosEs.cambiarBarrio),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('boton_abrir_guia_activo'),
                onPressed: () => _abrirGuia(context),
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text(TextosEs.abrirGuiaActivo),
              ),
            ),
          ],
        );
      case BarrioYaNoVigente(:final String nombreRespaldo):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            EstadoPantalla.barrioYaNoVigente(
              nombreRespaldo: nombreRespaldo,
              onElegirOtro: () => _abrirSeleccion(context),
            ),
            const SizedBox(height: 12),
            TarjetaResumenRecordatorios(
              onAbrirRecordatorios: () => _abrirRecordatorios(context),
            ),
            const SizedBox(height: 12),
            TarjetaResumenEstadoRecorrido(
              onAbrirRecorrido: () => _abrirRecorrido(context),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('boton_abrir_guia_activo'),
                onPressed: () => _abrirGuia(context),
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text(TextosEs.abrirGuiaActivo),
              ),
            ),
          ],
        );
      case BarrioNoVerificable(:final String nombreRespaldo):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            EstadoPantalla.barrioNoVerificable(
              nombreRespaldo: nombreRespaldo,
              onReintentar: reintentar,
              onCambiarBarrio: () => _abrirSeleccion(context),
            ),
            const SizedBox(height: 12),
            TarjetaResumenRecordatorios(
              onAbrirRecordatorios: () => _abrirRecordatorios(context),
            ),
            const SizedBox(height: 12),
            TarjetaResumenEstadoRecorrido(
              onAbrirRecorrido: () => _abrirRecorrido(context),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('boton_abrir_guia_activo'),
                onPressed: () => _abrirGuia(context),
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text(TextosEs.abrirGuiaActivo),
              ),
            ),
          ],
        );
      case BarrioActivo(:final BarrioConsultado barrio):
        return _VistaBarrioConfirmado(
          barrioConsultado: barrio,
          onReintentar: reintentar,
          onCambiarBarrio: () => _abrirSeleccion(context),
          onAbrirGuia: () => _abrirGuia(context),
          onAbrirRecordatorios: () => _abrirRecordatorios(context),
          onAbrirRecorrido: () => _abrirRecorrido(context),
        );
    }
  }
}

class _VistaBarrioConfirmado extends StatelessWidget {
  const _VistaBarrioConfirmado({
    required this.barrioConsultado,
    required this.onReintentar,
    required this.onCambiarBarrio,
    required this.onAbrirGuia,
    required this.onAbrirRecordatorios,
    required this.onAbrirRecorrido,
  });

  final BarrioConsultado barrioConsultado;
  final VoidCallback onReintentar;
  final VoidCallback onCambiarBarrio;
  final VoidCallback onAbrirGuia;
  final VoidCallback onAbrirRecordatorios;
  final VoidCallback onAbrirRecorrido;

  @override
  Widget build(BuildContext context) {
    final Barrio barrio = barrioConsultado.barrio;
    final String? parroquia = barrio.parroquia?.trim();
    final String? fuente = barrio.fuente?.trim();
    final DateTime? actualizadoEl = barrio.actualizadoEl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Orden de foco: cabecera de barrio -> indicador de estado -> contenido -> acciones.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[
                ColoresMarca.verdeBosque,
                ColoresMarca.verdeEsmeralda,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        barrio.nombreOficial,
                        key: const Key('titulo_barrio_activo'),
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                      ),
                      if (parroquia != null &&
                          parroquia.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          TextosEs.parroquiaLabel(parroquia),
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                        ),
                      ],
                    ],
                  ),
                  FilledButton.tonalIcon(
                    key: const Key('boton_cambiar_barrio'),
                    onPressed: onCambiarBarrio,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: ColoresMarca.verdeBosqueOscuro,
                    ),
                    icon: const Icon(Icons.swap_horiz),
                    label: const Text(TextosEs.cambiarBarrio),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                TextosEs.barrioSeleccionadoMensaje,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        IndicadorEstadoDato(
          fiabilidad: barrioConsultado.fiabilidad,
          origen: barrioConsultado.origen,
          anunciarCambios: true,
        ),
        if (barrioConsultado.origen == OrigenDato.cache) ...<Widget>[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('boton_reintentar_cache_activo'),
            onPressed: onReintentar,
            icon: const Icon(Icons.refresh),
            label: const Text(TextosEs.reintentar),
          ),
        ],
        const SizedBox(height: 16),
        SeccionHorariosBarrio(
          onCambiarBarrio: onCambiarBarrio,
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            if (constraints.maxWidth >= TemaApp.puntoQuiebreEscritorio - 80) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: TarjetaResumenRecordatorios(
                      onAbrirRecordatorios: onAbrirRecordatorios,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TarjetaResumenEstadoRecorrido(
                      onAbrirRecorrido: onAbrirRecorrido,
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: <Widget>[
                TarjetaResumenRecordatorios(
                  onAbrirRecordatorios: onAbrirRecordatorios,
                ),
                const SizedBox(height: 14),
                TarjetaResumenEstadoRecorrido(
                  onAbrirRecorrido: onAbrirRecorrido,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('boton_abrir_guia_activo'),
            onPressed: onAbrirGuia,
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text(TextosEs.abrirGuiaActivo),
          ),
        ),
        if ((fuente != null && fuente.isNotEmpty) ||
            actualizadoEl != null) ...<Widget>[
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (fuente != null && fuente.isNotEmpty)
                    Text(
                      TextosEs.fuenteLabel(fuente),
                      key: const Key('texto_fuente_barrio'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (fuente != null &&
                      fuente.isNotEmpty &&
                      actualizadoEl != null)
                    const SizedBox(height: 4),
                  if (actualizadoEl != null)
                    Text(
                      TextosEs.actualizadoLabel(
                        formatearFechaEs(actualizadoEl),
                      ),
                      key: const Key('texto_actualizado_barrio'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
