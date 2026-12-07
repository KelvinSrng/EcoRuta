import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/hora_minuto.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/turno_recoleccion.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/anticipacion_recordatorio.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/estado_permiso_notificacion.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/gestor_permiso_notificaciones.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/programador_notificaciones_locales.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/turno_programable.dart';

class NotificacionProgramadaFake {
  const NotificacionProgramadaFake({
    required this.turno,
    required this.nombreBarrio,
    required this.anticipacion,
    required this.datosConAdvertencia,
  });

  final TurnoProgramable turno;
  final String nombreBarrio;
  final AnticipacionRecordatorio anticipacion;
  final bool datosConAdvertencia;
}

class FakeProgramadorNotificacionesLocales
    implements ProgramadorNotificacionesLocales {
  final List<NotificacionProgramadaFake> programadas =
      <NotificacionProgramadaFake>[];

  bool inicializado = false;
  int conteoProgramaciones = 0;
  int conteoCancelaciones = 0;
  Object? errorAlInicializar;
  Object? errorAlProgramar;
  Object? errorAlCancelar;

  @override
  Future<void> inicializar() async {
    if (errorAlInicializar != null) {
      throw errorAlInicializar!;
    }
    inicializado = true;
  }

  @override
  Future<void> programarSemanal({
    required TurnoProgramable turno,
    required String nombreBarrio,
    required AnticipacionRecordatorio anticipacion,
    required bool datosConAdvertencia,
  }) async {
    if (errorAlProgramar != null) {
      throw errorAlProgramar!;
    }
    conteoProgramaciones++;
    programadas.removeWhere(
      (NotificacionProgramadaFake item) =>
          item.turno.notificacionId == turno.notificacionId,
    );
    programadas.add(
      NotificacionProgramadaFake(
        turno: turno,
        nombreBarrio: nombreBarrio,
        anticipacion: anticipacion,
        datosConAdvertencia: datosConAdvertencia,
      ),
    );
  }

  @override
  Future<void> cancelarTodas() async {
    if (errorAlCancelar != null) {
      throw errorAlCancelar!;
    }
    conteoCancelaciones++;
    programadas.clear();
  }

  @override
  Future<int> contarPendientes() async => programadas.length;
}

class FakeGestorPermisoNotificaciones implements GestorPermisoNotificaciones {
  FakeGestorPermisoNotificaciones({
    this.estadoActual = EstadoPermisoNotificacion.noSolicitado,
    this.resultadoAlSolicitar,
    this.resultadoAlAbrirAjustes = true,
    this.estadoAlVolverDeAjustes,
  });

  EstadoPermisoNotificacion estadoActual;
  EstadoPermisoNotificacion? resultadoAlSolicitar;
  bool resultadoAlAbrirAjustes;
  EstadoPermisoNotificacion? estadoAlVolverDeAjustes;

  int consultasEstado = 0;
  int solicitudesJustInTime = 0;
  int aperturasAjustes = 0;

  @override
  Future<EstadoPermisoNotificacion> consultarEstado({
    required bool solicitadoPreviamente,
  }) async {
    consultasEstado++;
    return estadoActual;
  }

  @override
  Future<EstadoPermisoNotificacion> solicitarJustInTime({
    required bool solicitadoPreviamente,
  }) async {
    solicitudesJustInTime++;
    estadoActual = resultadoAlSolicitar ?? EstadoPermisoNotificacion.concedido;
    return estadoActual;
  }

  @override
  Future<bool> abrirAjustesSistema() async {
    aperturasAjustes++;
    if (estadoAlVolverDeAjustes != null) {
      estadoActual = estadoAlVolverDeAjustes!;
    }
    return resultadoAlAbrirAjustes;
  }
}

abstract final class RecordatoriosFixture {
  /// Viernes 20 de noviembre de 2026, 06:15 en Loja (ECT UTC-5) = 11:15 UTC.
  static final DateTime fechaReferenciaAntesDelTurnoUtc =
      DateTime.utc(2026, 11, 20, 11, 15);

  /// Viernes 20 de noviembre de 2026, 06:45 en Loja (ECT UTC-5) = 11:45 UTC
  /// (aviso de 30 min para las 07:00 ya pasó hoy).
  static final DateTime fechaReferenciaAvisoPasadoHoyUtc =
      DateTime.utc(2026, 11, 20, 11, 45);

  static const String fuenteEjemplo =
      'Dato de ejemplo - Municipio de Loja (pruebas)';

  static final HorarioBarrio horarioCruceMedianoche = HorarioBarrio(
    barrioId: 'san-sebastian',
    turnos: const <TurnoRecoleccion>[
      TurnoRecoleccion(
        diaSemana: 2, // Martes 01:00 -> con 2 h antes avisa lunes 23:00
        horaInicioEstimada: HoraMinuto(hora: 1, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 3, minuto: 0),
        nombreFunda: 'Funda verde (orgánicos)',
        claveColorFunda: 'verde',
      ),
    ],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final HorarioBarrio horarioDosTurnosMismoDia = HorarioBarrio(
    barrioId: 'san-sebastian',
    turnos: const <TurnoRecoleccion>[
      TurnoRecoleccion(
        diaSemana: 5,
        horaInicioEstimada: HoraMinuto(hora: 7, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 9, minuto: 0),
        nombreFunda: 'Funda verde (orgánicos)',
        claveColorFunda: 'verde',
      ),
      TurnoRecoleccion(
        diaSemana: 5,
        horaInicioEstimada: HoraMinuto(hora: 18, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 20, minuto: 0),
        nombreFunda: 'Funda azul (reciclables)',
        claveColorFunda: 'azul',
      ),
    ],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final HorarioBarrio horarioMixto = HorarioBarrio(
    barrioId: 'san-sebastian',
    turnos: const <TurnoRecoleccion>[
      TurnoRecoleccion(
        diaSemana: 1,
        horaInicioEstimada: HoraMinuto(hora: 7, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 9, minuto: 0),
        nombreFunda: 'Funda verde (orgánicos)',
        claveColorFunda: 'verde',
      ),
      TurnoRecoleccion(
        diaSemana: 4,
        nombreFunda: 'Funda azul (reciclables)',
        claveColorFunda: 'azul',
      ),
    ],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );
}
