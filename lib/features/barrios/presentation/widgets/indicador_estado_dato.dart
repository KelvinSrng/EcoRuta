import 'package:flutter/material.dart';

import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../domain/fiabilidad.dart';
import '../../domain/origen_dato.dart';

String descripcionFiabilidad(Fiabilidad fiabilidad) {
  return switch (fiabilidad) {
    Fiabilidad.vigente => TextosEs.indicadorVigente,
    Fiabilidad.vencido => TextosEs.indicadorVencido,
    Fiabilidad.noConfirmado => TextosEs.indicadorNoConfirmado,
    Fiabilidad.incompleto => TextosEs.indicadorIncompleto,
  };
}

String resumenEstadoDatos({
  required Fiabilidad fiabilidad,
  required OrigenDato origen,
}) {
  final String textoFiabilidad = descripcionFiabilidad(fiabilidad);
  if (origen == OrigenDato.cache) {
    return '${TextosEs.indicadorCache}, $textoFiabilidad';
  }
  return textoFiabilidad;
}

class IndicadorEstadoDato extends StatelessWidget {
  const IndicadorEstadoDato({
    super.key,
    required this.fiabilidad,
    required this.origen,
    this.anunciarCambios = false,
  });

  final Fiabilidad fiabilidad;
  final OrigenDato origen;
  final bool anunciarCambios;

  @override
  Widget build(BuildContext context) {
    final List<Widget> etiquetas = <Widget>[
      if (origen == OrigenDato.cache)
        _EtiquetaEstado(
          icono: Icons.cloud_off,
          texto: TextosEs.indicadorCache,
          colorTexto: ColoresEstado.grisCacheTexto,
          colorFondo: ColoresEstado.grisCacheFondo,
          colorBorde: ColoresEstado.grisCacheBorde,
          anunciarCambios: anunciarCambios,
        ),
      _construirEtiquetaFiabilidad(fiabilidad),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: etiquetas,
    );
  }

  Widget _construirEtiquetaFiabilidad(Fiabilidad valor) {
    return switch (valor) {
      Fiabilidad.vigente => _EtiquetaEstado(
          icono: Icons.verified,
          texto: TextosEs.indicadorVigente,
          colorTexto: ColoresEstado.verdeConfirmadoTexto,
          colorFondo: ColoresEstado.verdeConfirmadoFondo,
          colorBorde: ColoresEstado.verdeConfirmadoBorde,
          anunciarCambios: anunciarCambios,
        ),
      Fiabilidad.vencido => _EtiquetaEstado(
          icono: Icons.history,
          texto: TextosEs.indicadorVencido,
          colorTexto: ColoresEstado.ambarAvisoTexto,
          colorFondo: ColoresEstado.ambarAvisoFondo,
          colorBorde: ColoresEstado.ambarAvisoBorde,
          anunciarCambios: anunciarCambios,
        ),
      Fiabilidad.noConfirmado => _EtiquetaEstado(
          icono: Icons.help_outline,
          texto: TextosEs.indicadorNoConfirmado,
          colorTexto: ColoresEstado.ambarAvisoTexto,
          colorFondo: ColoresEstado.ambarAvisoFondo,
          colorBorde: ColoresEstado.ambarAvisoBorde,
          anunciarCambios: anunciarCambios,
        ),
      Fiabilidad.incompleto => _EtiquetaEstado(
          icono: Icons.report_problem,
          texto: TextosEs.indicadorIncompleto,
          colorTexto: ColoresEstado.ambarOscuroTexto,
          colorFondo: ColoresEstado.ambarOscuroFondo,
          colorBorde: ColoresEstado.ambarOscuroBorde,
          anunciarCambios: anunciarCambios,
        ),
    };
  }
}

class _EtiquetaEstado extends StatelessWidget {
  const _EtiquetaEstado({
    required this.icono,
    required this.texto,
    required this.colorTexto,
    required this.colorFondo,
    required this.colorBorde,
    required this.anunciarCambios,
  });

  final IconData icono;
  final String texto;
  final Color colorTexto;
  final Color colorFondo;
  final Color colorBorde;
  final bool anunciarCambios;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: anunciarCambios,
      label: texto,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: colorFondo,
          border: Border.all(color: colorBorde),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icono, size: 18, color: colorTexto),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                texto,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorTexto,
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
