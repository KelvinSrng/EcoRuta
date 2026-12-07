import 'preferencia_barrio_usuario.dart';

abstract interface class PreferenciaBarrioStore {
  Future<PreferenciaBarrioUsuario?> leer();

  Future<void> guardar(PreferenciaBarrioUsuario preferencia);

  Future<void> borrar();
}
