import '../../../core/fecha/formato_fecha.dart';
import '../../../core/textos/textos_es.dart';
import 'turno_recoleccion.dart';

class TurnoConEstado {
  const TurnoConEstado({
    required this.turno,
    required this.esHoy,
    required this.concluidoHoy,
  });

  final TurnoRecoleccion turno;
  final bool esHoy;
  final bool concluidoHoy;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is TurnoConEstado &&
        other.turno == turno &&
        other.esHoy == esHoy &&
        other.concluidoHoy == concluidoHoy;
  }

  @override
  int get hashCode => Object.hash(turno, esHoy, concluidoHoy);
}

class ProximaRecoleccion {
  const ProximaRecoleccion({
    required this.turno,
    required this.diasRestantes,
    required this.etiquetaDia,
  });

  final TurnoRecoleccion turno;
  final int diasRestantes;
  final String etiquetaDia;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ProximaRecoleccion &&
        other.turno == turno &&
        other.diasRestantes == diasRestantes &&
        other.etiquetaDia == etiquetaDia;
  }

  @override
  int get hashCode => Object.hash(turno, diasRestantes, etiquetaDia);
}

List<TurnoRecoleccion> ordenarTurnosSemanal(List<TurnoRecoleccion> turnos) {
  final List<TurnoRecoleccion> copia = List<TurnoRecoleccion>.of(turnos);
  copia.sort((TurnoRecoleccion a, TurnoRecoleccion b) {
    final int cmpDia = a.diaSemana.compareTo(b.diaSemana);
    if (cmpDia != 0) {
      return cmpDia;
    }
    final int minA = a.horaInicioEstimada?.enMinutos ?? (1 << 20);
    final int minB = b.horaInicioEstimada?.enMinutos ?? (1 << 20);
    final int cmpHora = minA.compareTo(minB);
    if (cmpHora != 0) {
      return cmpHora;
    }
    return (a.nombreFunda ?? '').compareTo(b.nombreFunda ?? '');
  });
  return List<TurnoRecoleccion>.unmodifiable(copia);
}

List<TurnoConEstado> construirTurnosConEstado(
  List<TurnoRecoleccion> turnos,
  DateTime ahoraUtc,
) {
  final DateTime ahoraLoja = aHoraLoja(ahoraUtc);
  final int hoyDia = ahoraLoja.weekday;
  final int minutosActuales = ahoraLoja.hour * 60 + ahoraLoja.minute;
  final List<TurnoRecoleccion> ordenados = ordenarTurnosSemanal(turnos);

  return List<TurnoConEstado>.unmodifiable(
    ordenados.map((TurnoRecoleccion turno) {
      final bool esHoy = turno.diaSemana == hoyDia;
      final bool concluidoHoy = esHoy &&
          turno.horaFinEstimada != null &&
          minutosActuales > turno.horaFinEstimada!.enMinutos;
      return TurnoConEstado(
        turno: turno,
        esHoy: esHoy,
        concluidoHoy: concluidoHoy,
      );
    }),
  );
}

ProximaRecoleccion? calcularProximaRecoleccion(
  List<TurnoRecoleccion> turnos,
  DateTime ahoraUtc,
) {
  if (turnos.isEmpty) {
    return null;
  }

  final DateTime ahoraLoja = aHoraLoja(ahoraUtc);
  final int hoyDia = ahoraLoja.weekday;
  final int minutosActuales = ahoraLoja.hour * 60 + ahoraLoja.minute;
  final List<TurnoRecoleccion> ordenados = ordenarTurnosSemanal(turnos);

  for (int delta = 0; delta <= 7; delta++) {
    final int diaObjetivo = ((hoyDia - 1 + delta) % 7) + 1;
    for (final TurnoRecoleccion turno in ordenados) {
      if (turno.diaSemana != diaObjetivo) {
        continue;
      }
      if (delta == 0 &&
          turno.horaFinEstimada != null &&
          minutosActuales > turno.horaFinEstimada!.enMinutos) {
        continue;
      }
      final String etiqueta = switch (delta) {
        0 => TextosEs.hoy,
        1 => TextosEs.manana,
        _ => TextosEs.proximoDia(nombreDiaSemanaMinuscula(turno.diaSemana)),
      };
      return ProximaRecoleccion(
        turno: turno,
        diasRestantes: delta,
        etiquetaDia: etiqueta,
      );
    }
  }

  return null;
}
