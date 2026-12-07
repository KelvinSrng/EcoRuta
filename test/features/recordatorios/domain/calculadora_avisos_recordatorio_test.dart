import 'package:ecoruta_loja/features/horarios/domain/hora_minuto.dart';
import 'package:ecoruta_loja/features/horarios/domain/turno_recoleccion.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/anticipacion_recordatorio.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/calculadora_avisos_recordatorio.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/turno_programable.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/horarios_fixture.dart';
import '../../../fixtures/recordatorios_fixture.dart';

void main() {
  test('calcula avisos programables en ECT antes del turno del mismo día', () {
    // Viernes 20 nov 2026 06:15 ECT -> turno viernes 07:00 con 30 min = 06:30 hoy.
    final ResultadoCalculoAvisos resultado =
        CalculadoraAvisosRecordatorio.calcular(
      barrioId: 'san-sebastian',
      turnos: HorariosFixture.sanSebastian.turnos,
      anticipacion: AnticipacionRecordatorio.min30,
      ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
    );

    expect(resultado.cantidadTurnosExcluidos, 0);
    expect(resultado.turnosProgramables, hasLength(3));
    expect(resultado.proximoAviso, isNotNull);
    expect(resultado.proximoAviso!.diaSemanaRecoleccion, 5);
    expect(resultado.proximoAviso!.diaSemanaAviso, 5);
    expect(
      resultado.proximoAviso!.horaAviso,
      const HoraMinuto(hora: 6, minuto: 30),
    );
    expect(resultado.proximoAviso!.cruzaMedianoche, isFalse);
    expect(
      resultado.proximoAviso!.proximoDisparoLoja,
      DateTime.utc(2026, 11, 20, 6, 30),
    );
  });

  test('avanza a la siguiente ocurrencia si el aviso de hoy ya transcurrió',
      () {
    // Viernes 20 nov 2026 06:45 ECT: el aviso de hoy (06:30) ya pasó,
    // así que el próximo aviso debe ser el lunes 23 nov 2026 06:30.
    final ResultadoCalculoAvisos resultado =
        CalculadoraAvisosRecordatorio.calcular(
      barrioId: 'san-sebastian',
      turnos: HorariosFixture.sanSebastian.turnos,
      anticipacion: AnticipacionRecordatorio.min30,
      ahoraUtc: RecordatoriosFixture.fechaReferenciaAvisoPasadoHoyUtc,
    );

    expect(resultado.proximoAviso, isNotNull);
    expect(resultado.proximoAviso!.diaSemanaRecoleccion, 1);
    expect(
      resultado.proximoAviso!.proximoDisparoLoja,
      DateTime.utc(2026, 11, 23, 6, 30),
    );

    final TurnoProgramable turnoViernes = resultado.turnosProgramables
        .firstWhere((TurnoProgramable item) => item.diaSemanaRecoleccion == 5);
    expect(turnoViernes.proximoDisparoLoja, DateTime.utc(2026, 11, 27, 6, 30));
  });

  test('maneja cruce de medianoche moviendo el día del aviso a la noche previa',
      () {
    // Martes 01:00 con 2 h antes => Lunes 23:00 (2026-11-23 23:00).
    final ResultadoCalculoAvisos resultado =
        CalculadoraAvisosRecordatorio.calcular(
      barrioId: 'san-sebastian',
      turnos: RecordatoriosFixture.horarioCruceMedianoche.turnos,
      anticipacion: AnticipacionRecordatorio.h2,
      ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
    );

    expect(resultado.turnosProgramables, hasLength(1));
    final TurnoProgramable aviso = resultado.turnosProgramables.single;
    expect(aviso.diaSemanaRecoleccion, 2);
    expect(aviso.diaSemanaAviso, 1);
    expect(aviso.horaAviso, const HoraMinuto(hora: 23, minuto: 0));
    expect(aviso.cruzaMedianoche, isTrue);
    expect(aviso.proximoDisparoLoja, DateTime.utc(2026, 11, 23, 23, 0));
  });

  test('asigna IDs deterministas distintos para múltiples turnos el mismo día',
      () {
    final ResultadoCalculoAvisos resultado =
        CalculadoraAvisosRecordatorio.calcular(
      barrioId: 'san-sebastian',
      turnos: RecordatoriosFixture.horarioDosTurnosMismoDia.turnos,
      anticipacion: AnticipacionRecordatorio.min15,
      ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
    );

    expect(resultado.turnosProgramables, hasLength(2));
    expect(
      resultado.turnosProgramables[0].notificacionId,
      isNot(equals(resultado.turnosProgramables[1].notificacionId)),
    );
    expect(resultado.turnosProgramables[0].notificacionId, greaterThan(0));
    expect(resultado.turnosProgramables[1].notificacionId, greaterThan(0));
  });

  test('excluye turnos sin ventana horaria o sin funda sin inventar horas', () {
    final List<TurnoRecoleccion> turnosMixtos =
        RecordatoriosFixture.horarioMixto.turnos;
    final ResultadoCalculoAvisos resultado =
        CalculadoraAvisosRecordatorio.calcular(
      barrioId: 'san-sebastian',
      turnos: turnosMixtos,
      anticipacion: AnticipacionRecordatorio.min30,
      ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
    );

    expect(resultado.turnosProgramables, hasLength(1));
    expect(resultado.cantidadTurnosExcluidos, 1);
    expect(resultado.turnosProgramables.single.diaSemanaRecoleccion, 1);
  });
}
