import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/horarios/domain/fiabilidad_horario.dart';
import 'package:ecoruta_loja/features/horarios/domain/hora_minuto.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_consultado.dart';
import 'package:ecoruta_loja/features/horarios/domain/proxima_recoleccion.dart';
import 'package:ecoruta_loja/features/horarios/domain/turno_recoleccion.dart';

abstract final class HorariosFixture {
  /// Viernes 20 de noviembre de 2026, 06:30 en Loja (ECT UTC-5) = 11:30 UTC.
  static final DateTime fechaReferenciaUtc = DateTime.utc(2026, 11, 20, 11, 30);

  static const String fuenteEjemplo =
      'Dato de ejemplo - Municipio de Loja (pruebas)';

  static final HorarioBarrio sanSebastian = HorarioBarrio(
    barrioId: 'san-sebastian',
    turnos: const <TurnoRecoleccion>[
      TurnoRecoleccion(
        diaSemana: 1,
        horaInicioEstimada: HoraMinuto(hora: 7, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 9, minuto: 0),
        nombreFunda: 'Funda verde (orgánicos)',
        claveColorFunda: 'verde',
        nota: 'Sacar 15 minutos antes',
      ),
      TurnoRecoleccion(
        diaSemana: 3,
        horaInicioEstimada: HoraMinuto(hora: 7, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 9, minuto: 0),
        nombreFunda: 'Funda azul (reciclables)',
        claveColorFunda: 'azul',
      ),
      TurnoRecoleccion(
        diaSemana: 5,
        horaInicioEstimada: HoraMinuto(hora: 7, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 9, minuto: 0),
        nombreFunda: 'Funda negra (no aprovechables)',
        claveColorFunda: 'negra',
      ),
    ],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final HorarioBarrio jipiroVencido = HorarioBarrio(
    barrioId: 'jipiro',
    turnos: const <TurnoRecoleccion>[
      TurnoRecoleccion(
        diaSemana: 2,
        horaInicioEstimada: HoraMinuto(hora: 14, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 16, minuto: 0),
        nombreFunda: 'Funda verde (orgánicos)',
        claveColorFunda: 'verde',
      ),
      TurnoRecoleccion(
        diaSemana: 6,
        horaInicioEstimada: HoraMinuto(hora: 14, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 16, minuto: 0),
        nombreFunda: 'Funda negra (no aprovechables)',
        claveColorFunda: 'negra',
      ),
    ],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 10, 1, 12),
    activo: true,
  );

  static final HorarioBarrio motupeNoConfirmado = HorarioBarrio(
    barrioId: 'motupe-norte',
    turnos: const <TurnoRecoleccion>[
      TurnoRecoleccion(
        diaSemana: 4,
        horaInicioEstimada: HoraMinuto(hora: 8, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 10, minuto: 0),
        nombreFunda: 'Funda negra (rechazo)',
        claveColorFunda: 'negra',
      ),
    ],
    estadoConfirmacion: EstadoConfirmacion.noConfirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 18, 12),
    activo: true,
  );

  static final HorarioBarrio danielAlvarezParcial = HorarioBarrio(
    barrioId: 'daniel-alvarez',
    turnos: const <TurnoRecoleccion>[
      TurnoRecoleccion(
        diaSemana: 1,
        nombreFunda: 'Funda verde (orgánicos)',
        claveColorFunda: 'verde',
      ),
      TurnoRecoleccion(
        diaSemana: 4,
        horaInicioEstimada: HoraMinuto(hora: 15, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 17, minuto: 0),
      ),
    ],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 18, 12),
    activo: true,
  );

  static HorarioConsultado consultar(
    HorarioBarrio horario, {
    OrigenDato origen = OrigenDato.servidor,
    DateTime? ahoraUtc,
  }) {
    final DateTime referencia = ahoraUtc ?? fechaReferenciaUtc;
    return HorarioConsultado(
      horario: horario,
      origen: origen,
      fiabilidad: evaluarFiabilidadHorario(horario, referencia),
      turnosOrdenados: construirTurnosConEstado(horario.turnos, referencia),
      proxima: calcularProximaRecoleccion(horario.turnos, referencia),
    );
  }
}
