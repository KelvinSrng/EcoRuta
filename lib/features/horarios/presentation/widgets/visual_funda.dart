import 'package:flutter/material.dart';

import '../../../../core/tema/tema_app.dart';

class VisualFunda {
  const VisualFunda({
    required this.icono,
    required this.colorTexto,
    required this.colorFondo,
    required this.colorBorde,
  });

  final IconData icono;
  final Color colorTexto;
  final Color colorFondo;
  final Color colorBorde;
}

const VisualFunda _visualVerde = VisualFunda(
  icono: Icons.eco,
  colorTexto: Color(0xFF14532D),
  colorFondo: Color(0xFFDCFCE7),
  colorBorde: Color(0xFF86EFAC),
);

const VisualFunda _visualAzul = VisualFunda(
  icono: Icons.recycling,
  colorTexto: Color(0xFF1E3A8A),
  colorFondo: Color(0xFFDBEAFE),
  colorBorde: Color(0xFF93C5FD),
);

const VisualFunda _visualNegra = VisualFunda(
  icono: Icons.delete_outline,
  colorTexto: Color(0xFF1E293B),
  colorFondo: Color(0xFFE2E8F0),
  colorBorde: Color(0xFF64748B),
);

const VisualFunda _visualBlancaGris = VisualFunda(
  icono: Icons.inventory_2_outlined,
  colorTexto: Color(0xFF334155),
  colorFondo: Color(0xFFF1F5F9),
  colorBorde: Color(0xFF94A3B8),
);

const VisualFunda _visualNeutra = VisualFunda(
  icono: Icons.shopping_bag_outlined,
  colorTexto: Color(0xFF334155),
  colorFondo: Color(0xFFF1F5F9),
  colorBorde: Color(0xFF94A3B8),
);

const VisualFunda _visualPendiente = VisualFunda(
  icono: Icons.help_outline,
  colorTexto: ColoresEstado.ambarAvisoTexto,
  colorFondo: ColoresEstado.ambarAvisoFondo,
  colorBorde: ColoresEstado.ambarAvisoBorde,
);

VisualFunda resolverVisualFunda({
  required String? nombreFunda,
  required String? claveColorFunda,
}) {
  if (nombreFunda == null || nombreFunda.trim().isEmpty) {
    return _visualPendiente;
  }

  final String clave = (claveColorFunda ?? '').trim().toLowerCase();
  return switch (clave) {
    'verde' => _visualVerde,
    'azul' => _visualAzul,
    'negra' => _visualNegra,
    'blanca' || 'gris' => _visualBlancaGris,
    _ => _visualNeutra,
  };
}
