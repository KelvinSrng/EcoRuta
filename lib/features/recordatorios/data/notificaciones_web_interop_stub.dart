bool soportaNotificacionesNavegador() => false;

String estadoPermisoNotificacionNavegador() => 'unsupported';

Future<String> solicitarPermisoNotificacionNavegador() async => 'unsupported';

bool mostrarNotificacionNavegador({
  required String titulo,
  required String cuerpo,
  String? etiqueta,
}) =>
    false;
