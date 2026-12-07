import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:permission_handler/permission_handler.dart';

import '../domain/estado_permiso_notificacion.dart';
import '../domain/gestor_permiso_notificaciones.dart';
import 'notificaciones_web_interop.dart';

class GestorPermisoNotificacionesNativo implements GestorPermisoNotificaciones {
  const GestorPermisoNotificacionesNativo();

  @override
  Future<EstadoPermisoNotificacion> consultarEstado({
    required bool solicitadoPreviamente,
  }) async {
    try {
      final PermissionStatus estado = await Permission.notification.status;
      return _mapearEstado(estado);
    } on MissingPluginException {
      return EstadoPermisoNotificacion.noSolicitado;
    }
  }

  @override
  Future<EstadoPermisoNotificacion> solicitarJustInTime({
    required bool solicitadoPreviamente,
  }) async {
    try {
      final PermissionStatus actual = await Permission.notification.status;
      if (actual.isGranted || actual.isProvisional) {
        return EstadoPermisoNotificacion.concedido;
      }
      if (actual.isPermanentlyDenied || actual.isRestricted) {
        return EstadoPermisoNotificacion.denegadoPermanentemente;
      }

      final PermissionStatus resultado =
          await Permission.notification.request();
      return _mapearEstado(
        resultado,
        trasSolicitud: true,
        solicitadoPreviamente: solicitadoPreviamente,
      );
    } on MissingPluginException {
      return EstadoPermisoNotificacion.noSolicitado;
    }
  }

  @override
  Future<bool> abrirAjustesSistema() async {
    try {
      return await openAppSettings();
    } on MissingPluginException {
      return false;
    }
  }

  EstadoPermisoNotificacion _mapearEstado(
    PermissionStatus status, {
    bool trasSolicitud = false,
    bool solicitadoPreviamente = false,
  }) {
    if (status.isGranted || status.isProvisional) {
      return EstadoPermisoNotificacion.concedido;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return EstadoPermisoNotificacion.denegadoPermanentemente;
    }
    if (!trasSolicitud && !solicitadoPreviamente) {
      return EstadoPermisoNotificacion.noSolicitado;
    }
    return EstadoPermisoNotificacion.denegado;
  }
}

class GestorPermisoNotificacionesWeb implements GestorPermisoNotificaciones {
  const GestorPermisoNotificacionesWeb();

  EstadoPermisoNotificacion _mapearPermisoWeb(
    String raw, {
    required bool solicitadoPreviamente,
    required bool trasSolicitud,
  }) {
    return switch (raw) {
      'granted' => EstadoPermisoNotificacion.concedido,
      'denied' => EstadoPermisoNotificacion.denegadoPermanentemente,
      'default' => (trasSolicitud || solicitadoPreviamente)
          ? EstadoPermisoNotificacion.denegado
          : EstadoPermisoNotificacion.noSolicitado,
      _ => EstadoPermisoNotificacion.noSoportadoPlataforma,
    };
  }

  @override
  Future<EstadoPermisoNotificacion> consultarEstado({
    required bool solicitadoPreviamente,
  }) async {
    if (!soportaNotificacionesNavegador()) {
      return EstadoPermisoNotificacion.noSoportadoPlataforma;
    }
    return _mapearPermisoWeb(
      estadoPermisoNotificacionNavegador(),
      solicitadoPreviamente: solicitadoPreviamente,
      trasSolicitud: false,
    );
  }

  @override
  Future<EstadoPermisoNotificacion> solicitarJustInTime({
    required bool solicitadoPreviamente,
  }) async {
    if (!soportaNotificacionesNavegador()) {
      return EstadoPermisoNotificacion.noSoportadoPlataforma;
    }
    final String actual = estadoPermisoNotificacionNavegador();
    if (actual == 'granted') {
      return EstadoPermisoNotificacion.concedido;
    }
    if (actual == 'denied') {
      return EstadoPermisoNotificacion.denegadoPermanentemente;
    }
    final String respuesta = await solicitarPermisoNotificacionNavegador();
    return _mapearPermisoWeb(
      respuesta,
      solicitadoPreviamente: solicitadoPreviamente,
      trasSolicitud: true,
    );
  }

  @override
  Future<bool> abrirAjustesSistema() async => false;
}

class GestorPermisoNoOpEscritorio implements GestorPermisoNotificaciones {
  const GestorPermisoNoOpEscritorio();

  @override
  Future<EstadoPermisoNotificacion> consultarEstado({
    required bool solicitadoPreviamente,
  }) async {
    return EstadoPermisoNotificacion.noSolicitado;
  }

  @override
  Future<EstadoPermisoNotificacion> solicitarJustInTime({
    required bool solicitadoPreviamente,
  }) async {
    return EstadoPermisoNotificacion.denegado;
  }

  @override
  Future<bool> abrirAjustesSistema() async => false;
}

GestorPermisoNotificaciones crearGestorPermisoPorDefecto() {
  if (kIsWeb) {
    return const GestorPermisoNotificacionesWeb();
  }
  if (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    return const GestorPermisoNotificacionesNativo();
  }
  return const GestorPermisoNoOpEscritorio();
}
