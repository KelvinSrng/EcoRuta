import 'estado_horario_barrio.dart';

abstract interface class HorarioBarriosRepository {
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId);
}
