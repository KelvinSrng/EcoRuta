final RegExp _espaciosMultiples = RegExp(r'\s+');

String normalizarTexto(String entrada) {
  final String limpio = entrada.trim().toLowerCase();
  if (limpio.isEmpty) {
    return '';
  }

  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < limpio.length; i++) {
    final String ch = limpio[i];
    switch (ch) {
      case 'á' || 'à' || 'ä' || 'â':
        buffer.write('a');
      case 'é' || 'è' || 'ë' || 'ê':
        buffer.write('e');
      case 'í' || 'ì' || 'ï' || 'î':
        buffer.write('i');
      case 'ó' || 'ò' || 'ö' || 'ô':
        buffer.write('o');
      case 'ú' || 'ù' || 'ü' || 'û':
        buffer.write('u');
      case 'ñ':
        buffer.write('n');
      default:
        buffer.write(ch);
    }
  }

  return buffer.toString().replaceAll(_espaciosMultiples, ' ').trim();
}
