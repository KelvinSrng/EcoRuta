import '../../../core/fecha/formato_fecha.dart';
import '../../horarios/domain/hora_minuto.dart';
import '../../horarios/domain/turno_recoleccion.dart';
import 'anticipacion_recordatorio.dart';
import 'turno_programable.dart';

class ResultadoCalculoAvisos {
  const ResultadoCalculoAvisos({
    required this.turnosProgramables,
    required this.cantidadTurnosExcluidos,
    required this.proximoAviso,
  });

  final List<TurnoProgramable> turnosProgramables;
  final int cantidadTurnosExcluidos;
  final TurnoProgramable? proximoAviso;
}

abstract final class CalculadoraAvisosRecordatorio {
  static const int _minutosPorDia = 24 * 60;

  static ResultadoCalculoAvisos calcular({
    required String barrioId,
    required List<TurnoRecoleccion> turnos,
    required AnticipacionRecordatorio anticipacion,
    required DateTime ahoraUtc,
  }) {
    final DateTime ahoraLoja = aHoraLoja(ahoraUtc);
    final DateTime umbralMinimoDisparo = ahoraLoja.add(
      const Duration(minutes: 1),
    );

    final List<TurnoProgramable> programables = <TurnoProgramable>[];
    int excluidos = 0;

    for (final TurnoRecoleccion turno in turnos) {
      if (!turno.tieneVentanaHoraria || !turno.tieneFunda) {
        excluidos++;
        continue;
      }

      final HoraMinuto inicio = turno.horaInicioEstimada!;
      final HoraMinuto fin = turno.horaFinEstimada!;
      final String nombreFunda = turno.nombreFunda!.trim();

      final int minutosAvisoBruto = inicio.enMinutos - anticipacion.minutos;
      final bool cruzaMedianoche = minutosAvisoBruto < 0;
      final int minutosAviso =
          ((minutosAvisoBruto % _minutosPorDia) + _minutosPorDia) %
              _minutosPorDia;
      final int diaAviso = cruzaMedianoche
          ? ((turno.diaSemana - 2 + 7) % 7) + 1
          : turno.diaSemana;

      final HoraMinuto horaAviso = HoraMinuto(
        hora: minutosAviso ~/ 60,
        minuto: minutosAviso % 60,
      );

      final DateTime proximoDisparo = _siguienteOcurrenciaSemanal(
        diaSemanaAviso: diaAviso,
        horaAviso: horaAviso,
        ahoraLoja: ahoraLoja,
        umbralMinimo: umbralMinimoDisparo,
      );

      final int id = generarIdNotificacion(
        barrioId: barrioId,
        diaSemanaRecoleccion: turno.diaSemana,
        horaInicio: inicio,
        horaFin: fin,
        nombreFunda: nombreFunda,
      );

      programables.add(
        TurnoProgramable(
          notificacionId: id,
          diaSemanaRecoleccion: turno.diaSemana,
          horaInicioEstimada: inicio,
          horaFinEstimada: fin,
          nombreFunda: nombreFunda,
          claveColorFunda: turno.claveColorFunda,
          diaSemanaAviso: diaAviso,
          horaAviso: horaAviso,
          cruzaMedianoche: cruzaMedianoche,
          proximoDisparoLoja: proximoDisparo,
        ),
      );
    }

    programables.sort(
      (TurnoProgramable a, TurnoProgramable b) =>
          a.proximoDisparoLoja.compareTo(b.proximoDisparoLoja),
    );

    return ResultadoCalculoAvisos(
      turnosProgramables: List<TurnoProgramable>.unmodifiable(programables),
      cantidadTurnosExcluidos: excluidos,
      proximoAviso: programables.isEmpty ? null : programables.first,
    );
  }

  static DateTime _siguienteOcurrenciaSemanal({
    required int diaSemanaAviso,
    required HoraMinuto horaAviso,
    required DateTime ahoraLoja,
    required DateTime umbralMinimo,
  }) {
    DateTime candidato = DateTime.utc(
      ahoraLoja.year,
      ahoraLoja.month,
      ahoraLoja.day,
      horaAviso.hora,
      horaAviso.minuto,
    );

    while (candidato.weekday != diaSemanaAviso ||
        !candidato.isAfter(umbralMinimo)) {
      candidato = candidato.add(const Duration(days: 1));
    }
    return candidato;
  }

  /// Hash FNV-1a de 31 bits positivo para evitar colisiones entre turnos del mismo día.
  static int generarIdNotificacion({
    required String barrioId,
    required int diaSemanaRecoleccion,
    required HoraMinuto horaInicio,
    required HoraMinuto horaFin,
    required String nombreFunda,
  }) {
    final String semilla =
        '$barrioId|$diaSemanaRecoleccion|${horaInicio.formatear()}|${horaFin.formatear()}|$nombreFunda';
    int hash = 0x811c9dc5;
    for (final int codeUnit in semilla.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }
}
