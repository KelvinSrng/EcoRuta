import '../../../core/texto/normalizar_texto.dart';
import 'residuo_clasificado.dart';

abstract final class BuscadorResiduos {
  static List<ResiduoConsultado> ordenarAlfabeticamente(
    List<ResiduoConsultado> lista,
  ) {
    final List<ResiduoConsultado> ordenada = List<ResiduoConsultado>.of(lista);
    ordenada.sort(
      (ResiduoConsultado a, ResiduoConsultado b) =>
          normalizarTexto(a.residuo.nombre)
              .compareTo(normalizarTexto(b.residuo.nombre)),
    );
    return List<ResiduoConsultado>.unmodifiable(ordenada);
  }

  static List<ResiduoConsultado> filtrar(
    List<ResiduoConsultado> catalogo,
    String consulta,
  ) {
    final String consultaNorm = normalizarTexto(consulta);
    if (consultaNorm.isEmpty) {
      return ordenarAlfabeticamente(catalogo);
    }

    final List<String> tokens = consultaNorm
        .split(' ')
        .where((String t) => t.isNotEmpty)
        .toList(growable: false);

    final List<ResiduoConsultado> coincidencias = <ResiduoConsultado>[];
    for (final ResiduoConsultado item in catalogo) {
      if (_coincide(item.residuo, consultaNorm, tokens)) {
        coincidencias.add(item);
      }
    }

    coincidencias.sort((ResiduoConsultado a, ResiduoConsultado b) {
      final String nombreA = normalizarTexto(a.residuo.nombre);
      final String nombreB = normalizarTexto(b.residuo.nombre);
      final bool empiezaA = nombreA.startsWith(consultaNorm);
      final bool empiezaB = nombreB.startsWith(consultaNorm);
      if (empiezaA != empiezaB) {
        return empiezaA ? -1 : 1;
      }
      return nombreA.compareTo(nombreB);
    });

    return List<ResiduoConsultado>.unmodifiable(coincidencias);
  }

  static bool _coincide(
    ResiduoClasificado residuo,
    String consultaNorm,
    List<String> tokens,
  ) {
    final String nombreNorm = normalizarTexto(residuo.nombre);
    if (nombreNorm.contains(consultaNorm)) {
      return true;
    }

    final List<String> clavesNorm = residuo.palabrasClave
        .map(normalizarTexto)
        .where((String k) => k.isNotEmpty)
        .toList(growable: false);

    for (final String clave in clavesNorm) {
      if (clave.contains(consultaNorm)) {
        return true;
      }
    }

    if (tokens.length > 1) {
      final String textoCombinado = '$nombreNorm ${clavesNorm.join(' ')}';
      return tokens.every(textoCombinado.contains);
    }

    return false;
  }
}
