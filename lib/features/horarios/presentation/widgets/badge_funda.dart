import 'package:flutter/material.dart';

import '../../../../core/textos/textos_es.dart';
import 'visual_funda.dart';

class BadgeFunda extends StatelessWidget {
  const BadgeFunda({
    super.key,
    required this.nombreFunda,
    this.claveColorFunda,
    this.onTap,
  });

  final String? nombreFunda;
  final String? claveColorFunda;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String? nombreLimpio = nombreFunda?.trim();
    final bool tieneNombre = nombreLimpio != null && nombreLimpio.isNotEmpty;
    final String texto =
        tieneNombre ? nombreLimpio : TextosEs.fundaPendienteConfirmacion;
    final VisualFunda visual = resolverVisualFunda(
      nombreFunda: nombreLimpio,
      claveColorFunda: claveColorFunda,
    );

    final bool interactivo = onTap != null && tieneNombre;

    final Widget etiqueta = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: visual.colorFondo,
        border: Border.all(color: visual.colorBorde),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(visual.icono, size: 18, color: visual.colorTexto),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              texto,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: visual.colorTexto,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          if (interactivo) ...<Widget>[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, size: 18, color: visual.colorTexto),
          ],
        ],
      ),
    );

    if (!interactivo) {
      return Semantics(
        container: true,
        label: texto,
        excludeSemantics: true,
        child: etiqueta,
      );
    }

    return Semantics(
      container: true,
      button: true,
      label: '$texto. ${TextosEs.badgeFundaTactilHint}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(
            widthFactor: 1.0,
            child: etiqueta,
          ),
        ),
      ),
    );
  }
}
