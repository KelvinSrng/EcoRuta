import 'barrio.dart';
import 'fiabilidad.dart';
import 'origen_dato.dart';

class BarrioConsultado {
  const BarrioConsultado({
    required this.barrio,
    required this.origen,
    required this.fiabilidad,
  });

  final Barrio barrio;
  final OrigenDato origen;
  final Fiabilidad fiabilidad;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is BarrioConsultado &&
        other.barrio == barrio &&
        other.origen == origen &&
        other.fiabilidad == fiabilidad;
  }

  @override
  int get hashCode => Object.hash(barrio, origen, fiabilidad);
}
