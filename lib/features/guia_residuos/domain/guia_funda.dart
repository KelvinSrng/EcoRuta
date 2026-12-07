import '../../barrios/domain/barrio.dart';
import '../../barrios/domain/fiabilidad.dart';
import '../../barrios/domain/origen_dato.dart';

class GuiaFunda {
  const GuiaFunda({
    required this.id,
    required this.nombreFunda,
    this.claveColorFunda,
    this.esManejoEspecial = false,
    this.orden = 999,
    this.resumen,
    this.residuosIncluidos = const <String>[],
    this.residuosExcluidos = const <String>[],
    this.indicaciones,
    required this.estadoConfirmacion,
    this.fuente,
    this.actualizadoEl,
    required this.activo,
  });

  final String id;
  final String nombreFunda;
  final String? claveColorFunda;
  final bool esManejoEspecial;
  final int orden;
  final String? resumen;
  final List<String> residuosIncluidos;
  final List<String> residuosExcluidos;
  final String? indicaciones;
  final EstadoConfirmacion estadoConfirmacion;
  final String? fuente;
  final DateTime? actualizadoEl;
  final bool activo;
}

class CategoriaGuiaConsultada {
  const CategoriaGuiaConsultada({
    required this.categoria,
    required this.origen,
    required this.fiabilidad,
  });

  final GuiaFunda categoria;
  final OrigenDato origen;
  final Fiabilidad fiabilidad;

  // Regla Q2 + Principio V: categorías no confirmadas no muestran listas categóricas.
  bool get puedeMostrarInstrucciones => fiabilidad != Fiabilidad.noConfirmado;
}
