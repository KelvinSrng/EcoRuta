import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('Notification')
extension type _JsNotification._(JSObject _) implements JSObject {
  external factory _JsNotification(
    String title, [
    _JsNotificationOptions options,
  ]);

  external static String get permission;
  external static JSPromise<JSString> requestPermission();
}

extension type _JsNotificationOptions._(JSObject _) implements JSObject {
  external factory _JsNotificationOptions({
    String? body,
    String? tag,
  });
}

bool soportaNotificacionesNavegador() {
  try {
    return globalContext.has('Notification');
  } on Object catch (_) {
    return false;
  }
}

String estadoPermisoNotificacionNavegador() {
  if (!soportaNotificacionesNavegador()) {
    return 'unsupported';
  }
  try {
    return _JsNotification.permission;
  } on Object catch (_) {
    return 'unsupported';
  }
}

Future<String> solicitarPermisoNotificacionNavegador() async {
  if (!soportaNotificacionesNavegador()) {
    return 'unsupported';
  }
  try {
    final JSString resultado = await _JsNotification.requestPermission().toDart;
    return resultado.toDart;
  } on Object catch (_) {
    return 'denied';
  }
}

bool mostrarNotificacionNavegador({
  required String titulo,
  required String cuerpo,
  String? etiqueta,
}) {
  if (!soportaNotificacionesNavegador()) {
    return false;
  }
  try {
    if (_JsNotification.permission != 'granted') {
      return false;
    }
    _JsNotification(
      titulo,
      _JsNotificationOptions(
        body: cuerpo,
        tag: etiqueta,
      ),
    );
    return true;
  } on Object catch (_) {
    return false;
  }
}
