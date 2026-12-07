import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/fiabilidad.dart';
import 'package:ecoruta_loja/features/horarios/domain/fiabilidad_horario.dart';
import 'package:ecoruta_loja/features/horarios/domain/hora_minuto.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/turno_recoleccion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('evaluarFiabilidadHorario', () {
    final DateTime ahora = DateTime.utc(2026, 11, 26, 12);
    const TurnoRecoleccion turnoCompleto = TurnoRecoleccion(
      diaSemana: 1,
      horaInicioEstimada: HoraMinuto(hora: 7, minuto: 0),
      horaFinEstimada: HoraMinuto(hora: 9, minuto: 0),
      nombreFunda: 'Funda verde (orgánicos)',
      claveColorFunda: 'verde',
    );

    test(
        'prioriza incompleto si falta fuente, fecha, turnos o campos de un turno',
        () {
      final HorarioBarrio sinFuente = HorarioBarrio(
        barrioId: 'b1',
        turnos: const <TurnoRecoleccion>[turnoCompleto],
        estadoConfirmacion: EstadoConfirmacion.noConfirmado,
        fuente: null,
        actualizadoEl: ahora,
        activo: true,
      );
      final HorarioBarrio sinHoraEnTurno = HorarioBarrio(
        barrioId: 'b2',
        turnos: const <TurnoRecoleccion>[
          TurnoRecoleccion(diaSemana: 1, nombreFunda: 'Funda verde'),
        ],
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: ahora,
        activo: true,
      );
      final HorarioBarrio sinFundaEnTurno = HorarioBarrio(
        barrioId: 'b3',
        turnos: const <TurnoRecoleccion>[
          TurnoRecoleccion(
            diaSemana: 1,
            horaInicioEstimada: HoraMinuto(hora: 7, minuto: 0),
            horaFinEstimada: HoraMinuto(hora: 9, minuto: 0),
          ),
        ],
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: ahora,
        activo: true,
      );
      final HorarioBarrio fechaFutura = HorarioBarrio(
        barrioId: 'b4',
        turnos: const <TurnoRecoleccion>[turnoCompleto],
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: ahora.add(const Duration(days: 2)),
        activo: true,
      );

      expect(evaluarFiabilidadHorario(sinFuente, ahora), Fiabilidad.incompleto);
      expect(
        evaluarFiabilidadHorario(sinHoraEnTurno, ahora),
        Fiabilidad.incompleto,
      );
      expect(
        evaluarFiabilidadHorario(sinFundaEnTurno, ahora),
        Fiabilidad.incompleto,
      );
      expect(
        evaluarFiabilidadHorario(fechaFutura, ahora),
        Fiabilidad.incompleto,
      );
    });

    test('evalúa noConfirmado antes que vencido (>30 días)', () {
      final HorarioBarrio noConfirmadoAntiguo = HorarioBarrio(
        barrioId: 'b5',
        turnos: const <TurnoRecoleccion>[turnoCompleto],
        estadoConfirmacion: EstadoConfirmacion.noConfirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: ahora.subtract(const Duration(days: 45)),
        activo: true,
      );

      expect(
        evaluarFiabilidadHorario(noConfirmadoAntiguo, ahora),
        Fiabilidad.noConfirmado,
      );
    });

    test('aplica límite exacto de 30 días para vencido vs vigente', () {
      final HorarioBarrio exactamente30 = HorarioBarrio(
        barrioId: 'b6',
        turnos: const <TurnoRecoleccion>[turnoCompleto],
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: ahora.subtract(const Duration(days: 30)),
        activo: true,
      );
      final HorarioBarrio masDe30 = HorarioBarrio(
        barrioId: 'b7',
        turnos: const <TurnoRecoleccion>[turnoCompleto],
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: ahora.subtract(const Duration(days: 30, seconds: 1)),
        activo: true,
      );

      expect(
          evaluarFiabilidadHorario(exactamente30, ahora), Fiabilidad.vigente);
      expect(evaluarFiabilidadHorario(masDe30, ahora), Fiabilidad.vencido);
    });
  });
}
