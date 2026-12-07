import 'hora_minuto.dart';

class TurnoRecoleccion {
  const TurnoRecoleccion({
    required this.diaSemana,
    this.horaInicioEstimada,
    this.horaFinEstimada,
    this.nombreFunda,
    this.claveColorFunda,
    this.nota,
  });

  final int diaSemana;
  final HoraMinuto? horaInicioEstimada;
  final HoraMinuto? horaFinEstimada;
  final String? nombreFunda;
  final String? claveColorFunda;
  final String? nota;

  bool get tieneVentanaHoraria =>
      horaInicioEstimada != null && horaFinEstimada != null;

  bool get tieneFunda => nombreFunda != null && nombreFunda!.trim().isNotEmpty;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is TurnoRecoleccion &&
        other.diaSemana == diaSemana &&
        other.horaInicioEstimada == horaInicioEstimada &&
        other.horaFinEstimada == horaFinEstimada &&
        other.nombreFunda == nombreFunda &&
        other.claveColorFunda == claveColorFunda &&
        other.nota == nota;
  }

  @override
  int get hashCode => Object.hash(
        diaSemana,
        horaInicioEstimada,
        horaFinEstimada,
        nombreFunda,
        claveColorFunda,
        nota,
      );
}
