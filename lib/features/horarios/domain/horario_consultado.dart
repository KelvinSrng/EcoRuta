import '../../barrios/domain/fiabilidad.dart';
import '../../barrios/domain/origen_dato.dart';
import 'horario_barrio.dart';
import 'proxima_recoleccion.dart';

class HorarioConsultado {
  const HorarioConsultado({
    required this.horario,
    required this.origen,
    required this.fiabilidad,
    required this.turnosOrdenados,
    this.proxima,
  });

  final HorarioBarrio horario;
  final OrigenDato origen;
  final Fiabilidad fiabilidad;
  final List<TurnoConEstado> turnosOrdenados;
  final ProximaRecoleccion? proxima;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! HorarioConsultado) {
      return false;
    }
    if (turnosOrdenados.length != other.turnosOrdenados.length) {
      return false;
    }
    for (int i = 0; i < turnosOrdenados.length; i++) {
      if (turnosOrdenados[i] != other.turnosOrdenados[i]) {
        return false;
      }
    }
    return other.horario == horario &&
        other.origen == origen &&
        other.fiabilidad == fiabilidad &&
        other.proxima == proxima;
  }

  @override
  int get hashCode => Object.hash(
        horario,
        origen,
        fiabilidad,
        Object.hashAll(turnosOrdenados),
        proxima,
      );
}
