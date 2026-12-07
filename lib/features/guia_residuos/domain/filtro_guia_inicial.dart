import '../../../core/texto/normalizar_texto.dart';
import '../../barrios/domain/fiabilidad.dart';
import 'guia_funda.dart';

class FiltroGuiaInicial {
  const FiltroGuiaInicial({
    this.claveColorFunda,
    this.nombreFunda,
  });

  final String? claveColorFunda;
  final String? nombreFunda;

  bool get tieneFiltro {
    final String? clave = claveColorFunda?.trim();
    final String? nombre = nombreFunda?.trim();
    return (clave != null && clave.isNotEmpty) ||
        (nombre != null && nombre.isNotEmpty);
  }
}

sealed class ResultadoFiltroContextual {
  const ResultadoFiltroContextual();
}

class ContextualSinFiltro extends ResultadoFiltroContextual {
  const ContextualSinFiltro();
}

class ContextualCategoriaConfirmada extends ResultadoFiltroContextual {
  const ContextualCategoriaConfirmada(this.categoria);
  final CategoriaGuiaConsultada categoria;
}

class ContextualCategoriaNoConfirmada extends ResultadoFiltroContextual {
  const ContextualCategoriaNoConfirmada(this.categoria);
  final CategoriaGuiaConsultada categoria;
}

class ContextualFundaSinGuia extends ResultadoFiltroContextual {
  const ContextualFundaSinGuia(this.nombreFunda);
  final String nombreFunda;
}

ResultadoFiltroContextual resolverCategoriaContextual(
  FiltroGuiaInicial? filtro,
  List<CategoriaGuiaConsultada> categorias,
) {
  if (filtro == null || !filtro.tieneFiltro) {
    return const ContextualSinFiltro();
  }

  final String claveObjetivo = normalizarTexto(filtro.claveColorFunda ?? '');
  final String nombreObjetivo = normalizarTexto(filtro.nombreFunda ?? '');

  CategoriaGuiaConsultada? coincidencia;

  if (claveObjetivo.isNotEmpty && claveObjetivo != 'otra') {
    for (final CategoriaGuiaConsultada item in categorias) {
      if (item.categoria.esManejoEspecial) {
        continue;
      }
      final String clave =
          normalizarTexto(item.categoria.claveColorFunda ?? '');
      if (clave == claveObjetivo) {
        coincidencia = item;
        break;
      }
    }
  }

  if (coincidencia == null && nombreObjetivo.isNotEmpty) {
    for (final CategoriaGuiaConsultada item in categorias) {
      if (item.categoria.esManejoEspecial) {
        continue;
      }
      if (normalizarTexto(item.categoria.nombreFunda) == nombreObjetivo) {
        coincidencia = item;
        break;
      }
    }
  }

  if (coincidencia == null) {
    final String? nombreLimpio = filtro.nombreFunda?.trim();
    final String etiqueta = (nombreLimpio != null && nombreLimpio.isNotEmpty)
        ? nombreLimpio
        : (filtro.claveColorFunda?.trim() ?? '');
    return ContextualFundaSinGuia(etiqueta);
  }

  if (coincidencia.fiabilidad == Fiabilidad.noConfirmado) {
    return ContextualCategoriaNoConfirmada(coincidencia);
  }

  return ContextualCategoriaConfirmada(coincidencia);
}
