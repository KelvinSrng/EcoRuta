import '../../barrios/domain/barrio.dart';
import '../../barrios/domain/fiabilidad.dart';
import '../../barrios/domain/origen_dato.dart';

enum DisposicionResiduo {
  enFunda,
  manejoEspecial,
  sinClasificacionConfirmada,
}

class ResiduoClasificado {
  const ResiduoClasificado({
    required this.id,
    required this.nombre,
    this.palabrasClave = const <String>[],
    required this.disposicion,
    this.guiaFundaId,
    this.nombreFunda,
    this.claveColorFunda,
    this.nota,
    required this.estadoConfirmacion,
    this.fuente,
    this.actualizadoEl,
    required this.activo,
  });

  final String id;
  final String nombre;
  final List<String> palabrasClave;
  final DisposicionResiduo disposicion;
  final String? guiaFundaId;
  final String? nombreFunda;
  final String? claveColorFunda;
  final String? nota;
  final EstadoConfirmacion estadoConfirmacion;
  final String? fuente;
  final DateTime? actualizadoEl;
  final bool activo;
}

class ResiduoConsultado {
  const ResiduoConsultado({
    required this.residuo,
    required this.origen,
    required this.fiabilidad,
    this.nombreFundaEfectiva,
    this.claveColorFundaEfectiva,
  });

  final ResiduoClasificado residuo;
  final OrigenDato origen;
  final Fiabilidad fiabilidad;
  final String? nombreFundaEfectiva;
  final String? claveColorFundaEfectiva;

  // Regla Q2 + FR-006: no emitir funda ni instrucción si falta confirmación oficial.
  bool get puedeMostrarInstruccion =>
      fiabilidad != Fiabilidad.noConfirmado &&
      residuo.disposicion != DisposicionResiduo.sinClasificacionConfirmada;
}
