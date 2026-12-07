import '../../barrios/domain/barrio.dart';
import 'turno_recoleccion.dart';

class HorarioBarrio {
  const HorarioBarrio({
    required this.barrioId,
    required this.turnos,
    required this.estadoConfirmacion,
    this.fuente,
    this.actualizadoEl,
    required this.activo,
  });

  final String barrioId;
  final List<TurnoRecoleccion> turnos;
  final EstadoConfirmacion estadoConfirmacion;
  final String? fuente;
  final DateTime? actualizadoEl;
  final bool activo;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! HorarioBarrio) {
      return false;
    }
    if (turnos.length != other.turnos.length) {
      return false;
    }
    for (int i = 0; i < turnos.length; i++) {
      if (turnos[i] != other.turnos[i]) {
        return false;
      }
    }
    return barrioId == other.barrioId &&
        estadoConfirmacion == other.estadoConfirmacion &&
        fuente == other.fuente &&
        actualizadoEl == other.actualizadoEl &&
        activo == other.activo;
  }

  @override
  int get hashCode => Object.hash(
        barrioId,
        Object.hashAll(turnos),
        estadoConfirmacion,
        fuente,
        actualizadoEl,
        activo,
      );
}
