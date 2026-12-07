import '../../../core/textos/textos_es.dart';
import '../../barrios/domain/fiabilidad.dart';
import '../../barrios/domain/origen_dato.dart';
import 'guia_funda.dart';
import 'residuo_clasificado.dart';

class CategoriaEspecialConsultada {
  const CategoriaEspecialConsultada({
    required this.titulo,
    this.resumen,
    this.indicaciones,
    this.ejemplos = const <String>[],
    this.items = const <ResiduoConsultado>[],
    this.fuente,
    this.actualizadoEl,
    required this.origen,
    required this.fiabilidad,
  });

  final String titulo;
  final String? resumen;
  final String? indicaciones;
  final List<String> ejemplos;
  final List<ResiduoConsultado> items;
  final String? fuente;
  final DateTime? actualizadoEl;
  final OrigenDato origen;
  final Fiabilidad fiabilidad;

  bool get puedeMostrarInstrucciones => fiabilidad != Fiabilidad.noConfirmado;
}

class GuiaConsultada {
  const GuiaConsultada({
    required this.categorias,
    required this.residuos,
    this.seccionEspecial,
    required this.origen,
    required this.fiabilidadGeneral,
  });

  final List<CategoriaGuiaConsultada> categorias;
  final List<ResiduoConsultado> residuos;
  final CategoriaEspecialConsultada? seccionEspecial;
  final OrigenDato origen;
  final Fiabilidad fiabilidadGeneral;
}

CategoriaEspecialConsultada? construirSeccionEspecial({
  required List<CategoriaGuiaConsultada> categoriasEspeciales,
  required List<ResiduoConsultado> residuosEspeciales,
  required OrigenDato origen,
}) {
  if (categoriasEspeciales.isNotEmpty) {
    final CategoriaGuiaConsultada principal = categoriasEspeciales.first;
    final GuiaFunda cat = principal.categoria;
    return CategoriaEspecialConsultada(
      titulo: cat.nombreFunda.isNotEmpty
          ? cat.nombreFunda
          : TextosEs.manejoEspecialTitulo,
      resumen: cat.resumen,
      indicaciones: cat.indicaciones,
      ejemplos: cat.residuosIncluidos,
      items: List<ResiduoConsultado>.unmodifiable(residuosEspeciales),
      fuente: cat.fuente,
      actualizadoEl: cat.actualizadoEl,
      origen: principal.origen,
      fiabilidad: principal.fiabilidad,
    );
  }

  final List<ResiduoConsultado> confirmados = residuosEspeciales
      .where((ResiduoConsultado item) => item.puedeMostrarInstruccion)
      .toList(growable: false);
  if (confirmados.isEmpty) {
    return null;
  }

  Fiabilidad peor = Fiabilidad.vigente;
  String? fuente;
  DateTime? actualizadoEl;
  for (final ResiduoConsultado item in confirmados) {
    if (_prioridadFiabilidad(item.fiabilidad) < _prioridadFiabilidad(peor)) {
      peor = item.fiabilidad;
    }
    fuente ??= item.residuo.fuente;
    final DateTime? fecha = item.residuo.actualizadoEl;
    if (fecha != null &&
        (actualizadoEl == null || fecha.isBefore(actualizadoEl))) {
      actualizadoEl = fecha;
    }
  }

  return CategoriaEspecialConsultada(
    titulo: TextosEs.manejoEspecialTitulo,
    resumen: TextosEs.manejoEspecialAviso,
    items: List<ResiduoConsultado>.unmodifiable(confirmados),
    fuente: fuente,
    actualizadoEl: actualizadoEl,
    origen: origen,
    fiabilidad: peor,
  );
}

int _prioridadFiabilidad(Fiabilidad f) {
  return switch (f) {
    Fiabilidad.incompleto => 0,
    Fiabilidad.noConfirmado => 1,
    Fiabilidad.vencido => 2,
    Fiabilidad.vigente => 3,
  };
}
