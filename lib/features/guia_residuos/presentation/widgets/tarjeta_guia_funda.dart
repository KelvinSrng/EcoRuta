import 'package:flutter/material.dart';

import '../../../../core/fecha/formato_fecha.dart';
import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../../barrios/domain/fiabilidad.dart';
import '../../../barrios/domain/origen_dato.dart';
import '../../../barrios/presentation/widgets/indicador_estado_dato.dart';
import '../../../horarios/presentation/widgets/badge_funda.dart';
import '../../domain/guia_funda.dart';

class TarjetaGuiaFunda extends StatefulWidget {
  const TarjetaGuiaFunda({
    super.key,
    required this.categoriaConsultada,
    this.expandidaInicialmente = false,
  });

  final CategoriaGuiaConsultada categoriaConsultada;
  final bool expandidaInicialmente;

  @override
  State<TarjetaGuiaFunda> createState() => _TarjetaGuiaFundaState();
}

class _TarjetaGuiaFundaState extends State<TarjetaGuiaFunda> {
  late bool _expandida;

  @override
  void initState() {
    super.initState();
    _expandida = widget.expandidaInicialmente;
  }

  @override
  void didUpdateWidget(covariant TarjetaGuiaFunda oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.expandidaInicialmente && widget.expandidaInicialmente) {
      _expandida = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final GuiaFunda cat = widget.categoriaConsultada.categoria;
    final Fiabilidad fiabilidad = widget.categoriaConsultada.fiabilidad;
    final OrigenDato origen = widget.categoriaConsultada.origen;
    final bool puedeMostrar =
        widget.categoriaConsultada.puedeMostrarInstrucciones;
    final bool mostrarIndicadorEnCabecera =
        fiabilidad != Fiabilidad.vigente || origen == OrigenDato.cache;
    final String? fuente = cat.fuente?.trim();
    final DateTime? actualizadoEl = cat.actualizadoEl;

    if (!puedeMostrar) {
      // Regla Q2: oculta listas e indicaciones categóricas si no hay confirmación.
      return Semantics(
        container: true,
        child: Card(
          key: Key('tarjeta_guia_funda_${cat.id}'),
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  cat.nombreFunda,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                IndicadorEstadoDato(
                  fiabilidad: fiabilidad,
                  origen: origen,
                ),
                const SizedBox(height: 10),
                Text(
                  TextosEs.categoriaNoConfirmadaAviso,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: ColoresEstado.ambarAvisoTexto,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                if (fuente != null && fuente.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    TextosEs.fuenteLabel(fuente),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                if (actualizadoEl != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    TextosEs.actualizadoLabel(formatearFechaEs(actualizadoEl)),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    final String estadoDesc = resumenEstadoDatos(
      fiabilidad: fiabilidad,
      origen: origen,
    );

    return Card(
      key: Key('tarjeta_guia_funda_${cat.id}'),
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            button: true,
            toggled: _expandida,
            label: TextosEs.guiaCategoriaSemantics(
              nombre: cat.nombreFunda,
              estado: estadoDesc,
              expandida: _expandida,
            ),
            excludeSemantics: true,
            child: InkWell(
              key: Key('cabecera_guia_funda_${cat.id}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() {
                  _expandida = !_expandida;
                });
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: BadgeFunda(
                                nombreFunda: cat.nombreFunda,
                                claveColorFunda: cat.claveColorFunda,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _expandida ? Icons.expand_less : Icons.expand_more,
                          ),
                        ],
                      ),
                      if (cat.resumen != null &&
                          cat.resumen!.trim().isNotEmpty) ...<Widget>[
                        const SizedBox(height: 8),
                        Text(
                          cat.resumen!.trim(),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      if (mostrarIndicadorEnCabecera) ...<Widget>[
                        const SizedBox(height: 10),
                        IndicadorEstadoDato(
                          fiabilidad: fiabilidad,
                          origen: origen,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_expandida)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Divider(height: 20),
                  if (cat.residuosIncluidos.isNotEmpty) ...<Widget>[
                    _EncabezadoLista(
                      icono: Icons.check_circle_outline,
                      color: ColoresEstado.verdeConfirmadoTexto,
                      titulo: TextosEs.residuosSiVanTitulo,
                    ),
                    const SizedBox(height: 6),
                    for (final String item in cat.residuosIncluidos)
                      _ElementoLista(texto: item),
                    const SizedBox(height: 12),
                  ],
                  if (cat.residuosExcluidos.isNotEmpty) ...<Widget>[
                    _EncabezadoLista(
                      icono: Icons.cancel_outlined,
                      color: ColoresEstado.rojoErrorTexto,
                      titulo: TextosEs.residuosNoVanTitulo,
                    ),
                    const SizedBox(height: 6),
                    for (final String item in cat.residuosExcluidos)
                      _ElementoLista(texto: item),
                    const SizedBox(height: 12),
                  ],
                  if (cat.indicaciones != null &&
                      cat.indicaciones!.trim().isNotEmpty) ...<Widget>[
                    Text(
                      '${TextosEs.indicacionesOficialesTitulo}: ${cat.indicaciones!.trim()}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (!mostrarIndicadorEnCabecera) ...<Widget>[
                    IndicadorEstadoDato(
                      fiabilidad: fiabilidad,
                      origen: origen,
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (fuente != null && fuente.isNotEmpty) ...<Widget>[
                    Text(
                      TextosEs.fuenteLabel(fuente),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                  ],
                  if (actualizadoEl != null)
                    Text(
                      TextosEs.actualizadoLabel(
                        formatearFechaEs(actualizadoEl),
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EncabezadoLista extends StatelessWidget {
  const _EncabezadoLista({
    required this.icono,
    required this.color,
    required this.titulo,
  });

  final IconData icono;
  final Color color;
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icono, size: 20, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            titulo,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );
  }
}

class _ElementoLista extends StatelessWidget {
  const _ElementoLista({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('• '),
          Expanded(
            child: Text(
              texto,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
