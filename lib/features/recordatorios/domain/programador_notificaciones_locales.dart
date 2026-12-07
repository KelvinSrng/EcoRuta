import 'anticipacion_recordatorio.dart';
import 'turno_programable.dart';

class ExcepcionProgramacionLocal implements Exception {
  const ExcepcionProgramacionLocal(this.mensaje);

  final String mensaje;

  @override
  String toString() => 'ExcepcionProgramacionLocal($mensaje)';
}

class ExcepcionPlataformaNoSoportada implements Exception {
  const ExcepcionPlataformaNoSoportada(this.mensaje);

  final String mensaje;

  @override
  String toString() => 'ExcepcionPlataformaNoSoportada($mensaje)';
}

abstract interface class ProgramadorNotificacionesLocales {
  Future<void> inicializar();

  Future<void> programarSemanal({
    required TurnoProgramable turno,
    required String nombreBarrio,
    required AnticipacionRecordatorio anticipacion,
    required bool datosConAdvertencia,
  });

  Future<void> cancelarTodas();

  Future<int> contarPendientes();
}
