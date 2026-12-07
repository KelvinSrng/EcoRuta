import '../../../core/texto/normalizar_texto.dart';
import 'barrio.dart';
import 'barrio_consultado.dart';

abstract final class BuscadorBarrios {
  static List<BarrioConsultado> ordenarAlfabeticamente(
    List<BarrioConsultado> lista,
  ) {
    final List<BarrioConsultado> ordenada = List<BarrioConsultado>.of(lista);
    ordenada.sort(
      (BarrioConsultado a, BarrioConsultado b) =>
          normalizarTexto(a.barrio.nombreOficial)
              .compareTo(normalizarTexto(b.barrio.nombreOficial)),
    );
    return List<BarrioConsultado>.unmodifiable(ordenada);
  }

  static List<BarrioConsultado> filtrar(
    List<BarrioConsultado> catalogo,
    String consulta,
  ) {
    final String consultaNormalizada = normalizarTexto(consulta);
    if (consultaNormalizada.isEmpty) {
      return ordenarAlfabeticamente(catalogo);
    }

    final List<BarrioConsultado> coincidencias = <BarrioConsultado>[];
    for (final BarrioConsultado item in catalogo) {
      if (_coincide(item.barrio, consultaNormalizada)) {
        coincidencias.add(item);
      }
    }
    return ordenarAlfabeticamente(coincidencias);
  }

  static bool _coincide(Barrio barrio, String consultaNormalizada) {
    if (normalizarTexto(barrio.nombreOficial).contains(consultaNormalizada)) {
      return true;
    }
    final String? parroquia = barrio.parroquia;
    if (parroquia != null &&
        normalizarTexto(parroquia).contains(consultaNormalizada)) {
      return true;
    }
    for (final String alternativo in barrio.nombresAlternativos) {
      if (normalizarTexto(alternativo).contains(consultaNormalizada)) {
        return true;
      }
    }
    return false;
  }
}
