import 'estado_permiso_notificacion.dart';

abstract interface class GestorPermisoNotificaciones {
  Future<EstadoPermisoNotificacion> consultarEstado({
    required bool solicitadoPreviamente,
  });

  Future<EstadoPermisoNotificacion> solicitarJustInTime({
    required bool solicitadoPreviamente,
  });

  Future<bool> abrirAjustesSistema();
}
