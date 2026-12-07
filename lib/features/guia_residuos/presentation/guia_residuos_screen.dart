import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/tema_app.dart';
import '../../../core/textos/textos_es.dart';
import '../../../core/widgets/contenedor_responsivo.dart';
import '../../barrios/domain/estado_consulta_barrio.dart';
import '../../barrios/domain/fiabilidad.dart';
import '../../barrios/domain/origen_dato.dart';
import '../../barrios/presentation/widgets/estado_pantalla.dart';
import '../../barrios/presentation/widgets/indicador_estado_dato.dart';
import '../application/guia_residuos_controller.dart';
import '../domain/estado_guia_residuos.dart';
import '../domain/filtro_guia_inicial.dart';
import '../domain/guia_consultada.dart';
import '../domain/guia_funda.dart';
import '../domain/residuo_clasificado.dart';
import 'widgets/campo_busqueda_residuo.dart';
import 'widgets/tarjeta_guia_funda.dart';
import 'widgets/tarjeta_manejo_especial.dart';
import 'widgets/tarjeta_residuo.dart';

class GuiaResiduosScreen extends ConsumerStatefulWidget {
  const GuiaResiduosScreen({
    super.key,
    this.filtroInicial,
  });

  final FiltroGuiaInicial? filtroInicial;

  @override
  ConsumerState<GuiaResiduosScreen> createState() => _GuiaResiduosScreenState();
}

class _GuiaResiduosScreenState extends ConsumerState<GuiaResiduosScreen> {
  String? _filtroCategoriaId;

  @override
  void initState() {
    super.initState();
    if (widget.filtroInicial?.tieneFiltro ?? false) {
      Future<void>.microtask(() {
        if (mounted) {
          ref.read(busquedaResiduoProvider.notifier).limpiar();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<EstadoGuiaResiduos> guiaAsync =
        ref.watch(guiaResiduosControllerProvider);
    final String consulta = ref.watch(busquedaResiduoProvider);
    final List<ResiduoConsultado> filtrados =
        ref.watch(residuosFiltradosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(TextosEs.guiaResiduosTitulo),
      ),
      body: SafeArea(
        child: _construirCuerpo(
          context: context,
          guiaAsync: guiaAsync,
          consulta: consulta,
          filtrados: filtrados,
        ),
      ),
    );
  }

  Widget _construirCuerpo({
    required BuildContext context,
    required AsyncValue<EstadoGuiaResiduos> guiaAsync,
    required String consulta,
    required List<ResiduoConsultado> filtrados,
  }) {
    Future<void> reintentar() =>
        ref.read(guiaResiduosControllerProvider.notifier).reintentar();

    if (guiaAsync.isLoading && !guiaAsync.hasValue) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: EstadoPantalla(
          key: Key('estado_guia_cargando'),
          icono: Icons.hourglass_top,
          mensaje: TextosEs.cargandoGuia,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          cargando: true,
        ),
      );
    }

    if (guiaAsync.hasError) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: EstadoPantalla(
          key: const Key('estado_guia_error'),
          icono: Icons.error_outline,
          mensaje: TextosEs.guiaErrorServicio,
          colorTexto: ColoresEstado.rojoErrorTexto,
          colorFondo: ColoresEstado.rojoErrorFondo,
          colorBorde: ColoresEstado.rojoErrorBorde,
          textoAccionPrimaria: TextosEs.reintentar,
          onAccionPrimaria: reintentar,
        ),
      );
    }

    final EstadoGuiaResiduos estado =
        guiaAsync.valueOrNull ?? const GuiaCargando();

    switch (estado) {
      case GuiaCargando():
        return const Padding(
          padding: EdgeInsets.all(16),
          child: EstadoPantalla(
            key: Key('estado_guia_cargando'),
            icono: Icons.hourglass_top,
            mensaje: TextosEs.cargandoGuia,
            colorTexto: ColoresEstado.grisCacheTexto,
            colorFondo: ColoresEstado.grisCacheFondo,
            colorBorde: ColoresEstado.grisCacheBorde,
            cargando: true,
          ),
        );
      case GuiaCatalogoVacio():
        return Padding(
          padding: const EdgeInsets.all(16),
          child: EstadoPantalla(
            key: const Key('estado_guia_vacio'),
            icono: Icons.recycling,
            mensaje: TextosEs.guiaCatalogoVacio,
            colorTexto: ColoresEstado.ambarAvisoTexto,
            colorFondo: ColoresEstado.ambarAvisoFondo,
            colorBorde: ColoresEstado.ambarAvisoBorde,
            textoAccionPrimaria: TextosEs.reintentar,
            onAccionPrimaria: reintentar,
          ),
        );
      case GuiaSinConexionSinDatos():
        return Padding(
          padding: const EdgeInsets.all(16),
          child: EstadoPantalla(
            key: const Key('estado_guia_sin_conexion'),
            icono: Icons.wifi_off,
            mensaje: TextosEs.guiaSinConexionSinDatos,
            colorTexto: ColoresEstado.grisCacheTexto,
            colorFondo: ColoresEstado.grisCacheFondo,
            colorBorde: ColoresEstado.grisCacheBorde,
            textoAccionPrimaria: TextosEs.reintentar,
            onAccionPrimaria: reintentar,
          ),
        );
      case GuiaError(:final TipoError tipo):
        return Padding(
          padding: const EdgeInsets.all(16),
          child: EstadoPantalla(
            key: const Key('estado_guia_error'),
            icono: tipo == TipoError.tiempoAgotado
                ? Icons.schedule
                : Icons.error_outline,
            mensaje: tipo == TipoError.tiempoAgotado
                ? TextosEs.guiaErrorTiempoAgotado
                : TextosEs.guiaErrorServicio,
            colorTexto: ColoresEstado.rojoErrorTexto,
            colorFondo: ColoresEstado.rojoErrorFondo,
            colorBorde: ColoresEstado.rojoErrorBorde,
            textoAccionPrimaria: TextosEs.reintentar,
            onAccionPrimaria: reintentar,
          ),
        );
      case GuiaDisponible(:final GuiaConsultada guia):
        return _VistaGuiaDisponible(
          guia: guia,
          filtroInicial: widget.filtroInicial,
          filtroCategoriaId: _filtroCategoriaId,
          consulta: consulta,
          filtrados: filtrados,
          onReintentar: reintentar,
          onSeleccionarCategoria: (String? id) {
            setState(() {
              _filtroCategoriaId = id;
            });
          },
          onBuscarChanged: (String valor) =>
              ref.read(busquedaResiduoProvider.notifier).actualizar(valor),
          onLimpiarBusqueda: () =>
              ref.read(busquedaResiduoProvider.notifier).limpiar(),
        );
    }
  }
}

class _VistaGuiaDisponible extends StatelessWidget {
  const _VistaGuiaDisponible({
    required this.guia,
    required this.filtroInicial,
    required this.filtroCategoriaId,
    required this.consulta,
    required this.filtrados,
    required this.onReintentar,
    required this.onSeleccionarCategoria,
    required this.onBuscarChanged,
    required this.onLimpiarBusqueda,
  });

  final GuiaConsultada guia;
  final FiltroGuiaInicial? filtroInicial;
  final String? filtroCategoriaId;
  final String consulta;
  final List<ResiduoConsultado> filtrados;
  final VoidCallback onReintentar;
  final ValueChanged<String?> onSeleccionarCategoria;
  final ValueChanged<String> onBuscarChanged;
  final VoidCallback onLimpiarBusqueda;

  static const String _idEspecial = '__manejo_especial__';

  String _etiquetaCortaChip(CategoriaGuiaConsultada item) {
    final String clave =
        (item.categoria.claveColorFunda ?? '').trim().toLowerCase();
    return switch (clave) {
      'verde' => 'Funda verde',
      'azul' => 'Funda azul',
      'negra' => 'Funda negra',
      'blanca' => 'Funda blanca',
      'gris' => 'Funda gris',
      _ => item.categoria.nombreFunda,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ResultadoFiltroContextual resultadoContextual =
        resolverCategoriaContextual(filtroInicial, guia.categorias);

    final String? idExpandidoInicial =
        resultadoContextual is ContextualCategoriaConfirmada
            ? resultadoContextual.categoria.categoria.id
            : null;

    final bool mostrarReintentar = guia.origen == OrigenDato.cache ||
        guia.fiabilidadGeneral != Fiabilidad.vigente;

    final bool buscando = consulta.trim().isNotEmpty;
    final bool filtroEsEspecial = filtroCategoriaId == _idEspecial;
    final List<CategoriaGuiaConsultada> categoriasVisibles =
        filtroCategoriaId == null
            ? guia.categorias
            : (filtroEsEspecial
                ? const <CategoriaGuiaConsultada>[]
                : guia.categorias
                    .where((CategoriaGuiaConsultada c) =>
                        c.categoria.id == filtroCategoriaId)
                    .toList(growable: false));

    return SingleChildScrollView(
      child: ContenedorResponsivo(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (!buscando &&
                resultadoContextual
                    is ContextualCategoriaNoConfirmada) ...<Widget>[
              const _BannerContextual(
                key: Key('banner_contextual_no_confirmado'),
                mensaje: TextosEs.contextualNoConfirmadaBanner,
              ),
              const SizedBox(height: 12),
            ] else if (!buscando &&
                resultadoContextual is ContextualFundaSinGuia) ...<Widget>[
              _BannerContextual(
                key: const Key('banner_contextual_funda_sin_guia'),
                mensaje: TextosEs.contextualFundaSinGuia(
                  resultadoContextual.nombreFunda,
                ),
              ),
              const SizedBox(height: 12),
            ],
            Card(
              key: const Key('estado_general_guia'),
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    IndicadorEstadoDato(
                      fiabilidad: guia.fiabilidadGeneral,
                      origen: guia.origen,
                      anunciarCambios: true,
                    ),
                    if (mostrarReintentar) ...<Widget>[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        key: const Key('boton_reintentar_guia'),
                        onPressed: onReintentar,
                        icon: const Icon(Icons.refresh),
                        label: const Text(TextosEs.reintentar),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            CampoBusquedaResiduo(
              consulta: consulta,
              onChanged: onBuscarChanged,
              onLimpiar: onLimpiarBusqueda,
            ),
            const SizedBox(height: 12),
            if (!buscando &&
                (guia.categorias.isNotEmpty ||
                    guia.seccionEspecial != null)) ...<Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text(TextosEs.filtroGuiaTodas),
                    selected: filtroCategoriaId == null,
                    onSelected: (_) => onSeleccionarCategoria(null),
                  ),
                  for (final CategoriaGuiaConsultada cat in guia.categorias)
                    ChoiceChip(
                      label: Text(_etiquetaCortaChip(cat)),
                      selected: filtroCategoriaId == cat.categoria.id,
                      onSelected: (bool activo) => onSeleccionarCategoria(
                        activo ? cat.categoria.id : null,
                      ),
                    ),
                  if (guia.seccionEspecial != null)
                    ChoiceChip(
                      label: const Text(TextosEs.manejoEspecialBadge),
                      selected: filtroEsEspecial,
                      onSelected: (bool activo) => onSeleccionarCategoria(
                        activo ? _idEspecial : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    TextosEs.busquedasFrecuentesTitulo,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ColoresMarca.textoSecundario,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  for (final String sugerencia in TextosEs.busquedasRapidasGuia)
                    ActionChip(
                      label: Text(sugerencia),
                      onPressed: () => onBuscarChanged(sugerencia),
                    ),
                ],
              ),
              const SizedBox(height: 14),
            ] else
              const SizedBox(height: 16),
            if (buscando) ...<Widget>[
              if (filtrados.isEmpty)
                _EstadoBusquedaResiduoVacio(
                  consulta: consulta.trim(),
                  onLimpiar: onLimpiarBusqueda,
                )
              else
                for (int i = 0; i < filtrados.length; i++) ...<Widget>[
                  TarjetaResiduo(residuoConsultado: filtrados[i]),
                  if (i < filtrados.length - 1) const SizedBox(height: 12),
                ],
            ] else ...<Widget>[
              for (int i = 0; i < categoriasVisibles.length; i++) ...<Widget>[
                TarjetaGuiaFunda(
                  categoriaConsultada: categoriasVisibles[i],
                  expandidaInicialmente: categoriasVisibles[i].categoria.id ==
                          idExpandidoInicial ||
                      filtroCategoriaId == categoriasVisibles[i].categoria.id,
                ),
                if (i < categoriasVisibles.length - 1)
                  const SizedBox(height: 12),
              ],
              if (guia.seccionEspecial != null &&
                  (filtroCategoriaId == null || filtroEsEspecial)) ...<Widget>[
                if (categoriasVisibles.isNotEmpty) const SizedBox(height: 16),
                TarjetaManejoEspecial(seccion: guia.seccionEspecial!),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _BannerContextual extends StatelessWidget {
  const _BannerContextual({
    super.key,
    required this.mensaje,
  });

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ColoresEstado.ambarAvisoFondo,
          border: Border.all(color: ColoresEstado.ambarAvisoBorde),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(
              Icons.info_outline,
              color: ColoresEstado.ambarAvisoTexto,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                mensaje,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ColoresEstado.ambarAvisoTexto,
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

class _EstadoBusquedaResiduoVacio extends StatelessWidget {
  const _EstadoBusquedaResiduoVacio({
    required this.consulta,
    required this.onLimpiar,
  });

  final String consulta;
  final VoidCallback onLimpiar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('estado_busqueda_residuo_vacio'),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ColoresEstado.ambarAvisoFondo,
          border: Border.all(color: ColoresEstado.ambarAvisoBorde),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.help_outline,
                  color: ColoresEstado.ambarAvisoTexto,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        TextosEs.busquedaResiduoSinConfirmacion(consulta),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: ColoresEstado.ambarAvisoTexto,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        TextosEs.busquedaResiduoSinConfirmacionDetalle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: ColoresEstado.ambarAvisoTexto,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: <Widget>[
                FilledButton(
                  onPressed: onLimpiar,
                  child: const Text(TextosEs.limpiarBusqueda),
                ),
                OutlinedButton(
                  onPressed: onLimpiar,
                  child: const Text(TextosEs.explorarCategorias),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
