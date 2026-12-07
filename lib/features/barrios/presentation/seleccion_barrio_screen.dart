import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app.dart';
import '../../../core/tema/tema_app.dart';
import '../../../core/texto/normalizar_texto.dart';
import '../../../core/textos/textos_es.dart';
import '../application/barrio_activo_controller.dart';
import '../application/catalogo_barrios_controller.dart';
import '../domain/barrio_consultado.dart';
import '../domain/estado_barrio_activo.dart';
import '../domain/estado_consulta_barrio.dart';
import '../domain/origen_dato.dart';
import 'widgets/campo_busqueda_barrio.dart';
import 'widgets/estado_pantalla.dart';
import 'widgets/item_barrio.dart';

class SeleccionBarrioScreen extends ConsumerStatefulWidget {
  const SeleccionBarrioScreen({super.key});

  @override
  ConsumerState<SeleccionBarrioScreen> createState() =>
      _SeleccionBarrioScreenState();
}

class _SeleccionBarrioScreenState extends ConsumerState<SeleccionBarrioScreen> {
  bool _seleccionando = false;
  String? _parroquiaSeleccionada;

  Future<void> _seleccionar(BarrioConsultado item) async {
    if (_seleccionando) {
      return;
    }
    setState(() {
      _seleccionando = true;
    });
    try {
      final bool guardado = await ref
          .read(barrioActivoControllerProvider.notifier)
          .seleccionarBarrio(item);
      if (!mounted) {
        return;
      }
      if (guardado) {
        ref.read(busquedaBarrioProvider.notifier).limpiar();
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _seleccionando = false;
        });
      }
    }
  }

  List<String> _extraerParroquias(EstadoConsultaBarrio? estado) {
    if (estado is! ConsultaDisponible) {
      return const <String>[];
    }
    final Set<String> unicas = <String>{};
    for (final BarrioConsultado item in estado.barrios) {
      final String? parroquia = item.barrio.parroquia?.trim();
      if (parroquia != null && parroquia.isNotEmpty) {
        unicas.add(parroquia);
      }
    }
    final List<String> ordenadas = unicas.toList()..sort();
    return ordenadas;
  }

  List<BarrioConsultado> _aplicarFiltroParroquia(
    List<BarrioConsultado> items,
  ) {
    final String? seleccionada = _parroquiaSeleccionada;
    if (seleccionada == null || seleccionada.isEmpty) {
      return items;
    }
    final String objetivo = normalizarTexto(seleccionada);
    return items.where((BarrioConsultado item) {
      final String? p = item.barrio.parroquia?.trim();
      if (p == null || p.isEmpty) {
        return false;
      }
      return normalizarTexto(p) == objetivo;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<EstadoConsultaBarrio> catalogoAsync =
        ref.watch(catalogoBarriosControllerProvider);
    final AsyncValue<EstadoBarrioActivo> activoAsync =
        ref.watch(barrioActivoControllerProvider);
    final String consulta = ref.watch(busquedaBarrioProvider);
    final List<BarrioConsultado> filtrados = _aplicarFiltroParroquia(
      ref.watch(barriosFiltradosProvider),
    );
    final List<String> parroquias =
        _extraerParroquias(catalogoAsync.valueOrNull);
    if (_parroquiaSeleccionada != null &&
        !parroquias.contains(_parroquiaSeleccionada)) {
      _parroquiaSeleccionada = null;
    }

    final bool sinBarrioActivo = activoAsync.valueOrNull is BarrioSinSeleccion;

    return Scaffold(
      appBar: AppBar(
        title: const Text(TextosEs.seleccionTitulo),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double padHorizontal = math.max(
              16.0,
              (constraints.maxWidth - TemaApp.anchoMaximoContenido) / 2,
            );
            final bool usarDosColumnas = constraints.maxWidth >= 640;

            return CustomScrollView(
              slivers: <Widget>[
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    padHorizontal,
                    10,
                    padHorizontal,
                    6,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _HeroBienvenidaBarrios(
                          sinBarrioActivo: sinBarrioActivo,
                          onAbrirGuia: () => Navigator.of(context)
                              .pushNamed(EcoRutaApp.rutaGuiaResiduos),
                          onAbrirRecorrido: () => Navigator.of(context)
                              .pushNamed(EcoRutaApp.rutaEstadoRecorrido),
                        ),
                        if (catalogoAsync.valueOrNull
                            case final ConsultaDisponible disponible
                            when disponible.origen ==
                                OrigenDato.cache) ...<Widget>[
                          const SizedBox(height: 8),
                          _BannerCacheLista(
                            onReintentar: () => ref
                                .read(
                                    catalogoBarriosControllerProvider.notifier)
                                .reintentar(),
                          ),
                        ],
                        if (catalogoAsync.valueOrNull
                            is ConsultaDisponible) ...<Widget>[
                          const SizedBox(height: 8),
                          CampoBusquedaBarrio(
                            consulta: consulta,
                            onChanged: (String valor) => ref
                                .read(busquedaBarrioProvider.notifier)
                                .actualizar(valor),
                            onLimpiar: () => ref
                                .read(busquedaBarrioProvider.notifier)
                                .limpiar(),
                          ),
                          if (parroquias.length > 2) ...<Widget>[
                            const SizedBox(height: 8),
                            _SelectorParroquiaChips(
                              parroquias: parroquias,
                              seleccionada: _parroquiaSeleccionada,
                              onSeleccionar: (String? valor) {
                                setState(() {
                                  _parroquiaSeleccionada = valor;
                                });
                              },
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                ..._construirCuerpoSlivers(
                  catalogoAsync: catalogoAsync,
                  consulta: consulta,
                  filtrados: filtrados,
                  padHorizontal: padHorizontal,
                  usarDosColumnas: usarDosColumnas,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _construirCuerpoSlivers({
    required AsyncValue<EstadoConsultaBarrio> catalogoAsync,
    required String consulta,
    required List<BarrioConsultado> filtrados,
    required double padHorizontal,
    required bool usarDosColumnas,
  }) {
    Future<void> reintentar() =>
        ref.read(catalogoBarriosControllerProvider.notifier).reintentar();

    if (catalogoAsync.isLoading && !catalogoAsync.hasValue) {
      return <Widget>[
        SliverPadding(
          padding:
              EdgeInsets.symmetric(horizontal: padHorizontal, vertical: 16),
          sliver: SliverToBoxAdapter(
            child: EstadoPantalla.cargando(),
          ),
        ),
      ];
    }

    if (catalogoAsync.hasError) {
      return <Widget>[
        SliverPadding(
          padding:
              EdgeInsets.symmetric(horizontal: padHorizontal, vertical: 16),
          sliver: SliverToBoxAdapter(
            child: EstadoPantalla.error(
              tipo: TipoError.servicio,
              onReintentar: reintentar,
            ),
          ),
        ),
      ];
    }

    final EstadoConsultaBarrio estado =
        catalogoAsync.valueOrNull ?? const ConsultaCargando();

    switch (estado) {
      case ConsultaCargando():
        return <Widget>[
          SliverPadding(
            padding:
                EdgeInsets.symmetric(horizontal: padHorizontal, vertical: 16),
            sliver: SliverToBoxAdapter(
              child: EstadoPantalla.cargando(),
            ),
          ),
        ];
      case ConsultaSinConexionSinDatos():
        return <Widget>[
          SliverPadding(
            padding:
                EdgeInsets.symmetric(horizontal: padHorizontal, vertical: 16),
            sliver: SliverToBoxAdapter(
              child: EstadoPantalla.sinConexionSinDatos(
                onReintentar: reintentar,
              ),
            ),
          ),
        ];
      case ConsultaError(:final TipoError tipo):
        return <Widget>[
          SliverPadding(
            padding:
                EdgeInsets.symmetric(horizontal: padHorizontal, vertical: 16),
            sliver: SliverToBoxAdapter(
              child: EstadoPantalla.error(
                tipo: tipo,
                onReintentar: reintentar,
              ),
            ),
          ),
        ];
      case ConsultaCatalogoVacio():
        return <Widget>[
          SliverPadding(
            padding:
                EdgeInsets.symmetric(horizontal: padHorizontal, vertical: 16),
            sliver: SliverToBoxAdapter(
              child: EstadoPantalla.catalogoVacio(
                onReintentar: reintentar,
              ),
            ),
          ),
        ];
      case ConsultaDisponible():
        if (filtrados.isEmpty) {
          final String textoBusqueda = consulta.trim().isNotEmpty
              ? consulta.trim()
              : (_parroquiaSeleccionada ?? '');
          return <Widget>[
            SliverPadding(
              padding:
                  EdgeInsets.symmetric(horizontal: padHorizontal, vertical: 16),
              sliver: SliverToBoxAdapter(
                child: EstadoPantalla.busquedaSinResultados(
                  busqueda: textoBusqueda,
                  onLimpiar: () {
                    setState(() {
                      _parroquiaSeleccionada = null;
                    });
                    ref.read(busquedaBarrioProvider.notifier).limpiar();
                  },
                ),
              ),
            ),
          ];
        }
        if (usarDosColumnas) {
          final int filas = (filtrados.length + 1) ~/ 2;
          return <Widget>[
            SliverPadding(
              padding: EdgeInsets.fromLTRB(padHorizontal, 8, padHorizontal, 24),
              sliver: SliverList.separated(
                itemCount: filas,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (BuildContext context, int filaIndex) {
                  final int i1 = filaIndex * 2;
                  final int i2 = i1 + 1;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: ItemBarrio(
                          item: filtrados[i1],
                          onTap: _seleccionando
                              ? null
                              : () => _seleccionar(filtrados[i1]),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: i2 < filtrados.length
                            ? ItemBarrio(
                                item: filtrados[i2],
                                onTap: _seleccionando
                                    ? null
                                    : () => _seleccionar(filtrados[i2]),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ];
        }
        return <Widget>[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(padHorizontal, 8, padHorizontal, 24),
            sliver: SliverList.separated(
              itemCount: filtrados.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (BuildContext context, int index) {
                final BarrioConsultado item = filtrados[index];
                return ItemBarrio(
                  item: item,
                  onTap: _seleccionando ? null : () => _seleccionar(item),
                );
              },
            ),
          ),
        ];
    }
  }
}

class _HeroBienvenidaBarrios extends StatelessWidget {
  const _HeroBienvenidaBarrios({
    required this.sinBarrioActivo,
    required this.onAbrirGuia,
    required this.onAbrirRecorrido,
  });

  final bool sinBarrioActivo;
  final VoidCallback onAbrirGuia;
  final VoidCallback onAbrirRecorrido;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[
                ColoresMarca.verdeBosque,
                ColoresMarca.verdeEsmeralda,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.recycling,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      TextosEs.heroBienvenidaTitulo,
                      style: tema.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      TextosEs.avisoSinPermisoUbicacion,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (sinBarrioActivo) ...<Widget>[
          const SizedBox(height: 6),
          _BannerFuncionesDependientesSinBarrio(
            onAbrirGuia: onAbrirGuia,
            onAbrirRecorrido: onAbrirRecorrido,
          ),
        ],
      ],
    );
  }
}

class _SelectorParroquiaChips extends StatelessWidget {
  const _SelectorParroquiaChips({
    required this.parroquias,
    required this.seleccionada,
    required this.onSeleccionar,
  });

  final List<String> parroquias;
  final String? seleccionada;
  final ValueChanged<String?> onSeleccionar;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: <Widget>[
        ChoiceChip(
          label: const Text(TextosEs.todasLasParroquias),
          selected: seleccionada == null,
          visualDensity: VisualDensity.compact,
          onSelected: (_) => onSeleccionar(null),
        ),
        for (final String parroquia in parroquias)
          ChoiceChip(
            label: Text(parroquia),
            selected: seleccionada == parroquia,
            visualDensity: VisualDensity.compact,
            onSelected: (bool activo) =>
                onSeleccionar(activo ? parroquia : null),
          ),
      ],
    );
  }
}

class _BannerFuncionesDependientesSinBarrio extends StatelessWidget {
  const _BannerFuncionesDependientesSinBarrio({
    required this.onAbrirGuia,
    required this.onAbrirRecorrido,
  });

  final VoidCallback onAbrirGuia;
  final VoidCallback onAbrirRecorrido;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    return Container(
      key: const Key('banner_funciones_sin_barrio'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: ColoresMarca.bordeTarjeta),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            TextosEs.funcionesDependientesSinBarrio,
            style: tema.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: ColoresMarca.textoSecundario,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: <Widget>[
              Semantics(
                hint: TextosEs.funcionesDependientesHint,
                child: OutlinedButton(
                  key: const Key('boton_funciones_deshabilitado'),
                  onPressed: null,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text(TextosEs.proximasFuncionesTitulo),
                ),
              ),
              OutlinedButton.icon(
                key: const Key('boton_abrir_guia_sin_barrio'),
                onPressed: onAbrirGuia,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                icon: const Icon(Icons.menu_book_outlined, size: 16),
                label: const Text(TextosEs.abrirGuiaSinBarrio),
              ),
              OutlinedButton.icon(
                key: const Key('boton_abrir_recorrido_sin_barrio'),
                onPressed: onAbrirRecorrido,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                icon: const Icon(Icons.local_shipping_outlined, size: 16),
                label: const Text(TextosEs.abrirRecorridoSinBarrio),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BannerCacheLista extends StatelessWidget {
  const _BannerCacheLista({required this.onReintentar});

  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('banner_cache_lista'),
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ColoresEstado.grisCacheFondo,
          border: Border.all(color: ColoresEstado.grisCacheBorde),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Icon(Icons.cloud_off, color: ColoresEstado.grisCacheTexto),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    TextosEs.indicadorCache,
                    style: TextStyle(
                      color: ColoresEstado.grisCacheTexto,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('boton_reintentar_cache_lista'),
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text(TextosEs.reintentar),
            ),
          ],
        ),
      ),
    );
  }
}
