import 'package:ecoruta_loja/core/texto/normalizar_texto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizarTexto', () {
    test('elimina tildes, diéresis, ñ, mayúsculas y espacios extras', () {
      expect(normalizarTexto('  San Sebastián  '), 'san sebastian');
      expect(normalizarTexto('JIPIRO   ALTO'), 'jipiro alto');
      expect(normalizarTexto('Árbol Güeñes Ñandú'), 'arbol guenes nandu');
      expect(normalizarTexto('   '), '');
    });
  });
}
