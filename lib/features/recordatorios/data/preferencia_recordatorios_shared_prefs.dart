import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/anticipacion_recordatorio.dart';
import '../domain/configuracion_recordatorios.dart';
import '../domain/preferencia_recordatorios_store.dart';

class PreferenciaRecordatoriosSharedPrefs
    implements PreferenciaRecordatoriosStore {
  PreferenciaRecordatoriosSharedPrefs({required SharedPreferences prefs})
      : _prefs = prefs;

  static const String clavePreferencia = 'ecoruta.recordatorios_locales.v1';

  final SharedPreferences _prefs;

  @override
  Future<ConfiguracionRecordatorios?> leer() async {
    final String? raw = _prefs.getString(clavePreferencia);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }

    try {
      final Object? decodificado = jsonDecode(raw);
      if (decodificado is! Map<String, Object?>) {
        await borrar();
        return null;
      }

      final Object? rawEstado = decodificado['estado'];
      final Object? rawMinutos = decodificado['minutosAnticipacion'];
      final Object? rawBarrioId = decodificado['barrioIdVinculado'];
      final Object? rawFecha = decodificado['actualizadoEl'];
      final Object? rawPermisoSolicitado =
          decodificado['permisoSolicitadoPreviamente'];

      final EstadoConfiguracionLocal? estado = rawEstado is String
          ? EstadoConfiguracionLocal.desdeClave(rawEstado)
          : null;
      final AnticipacionRecordatorio? anticipacion = rawMinutos is int
          ? AnticipacionRecordatorio.desdeMinutos(rawMinutos)
          : null;

      DateTime? actualizadoEl;
      if (rawFecha is String) {
        actualizadoEl = DateTime.tryParse(rawFecha)?.toUtc();
      }

      final String? barrioId =
          (rawBarrioId is String && rawBarrioId.trim().isNotEmpty)
              ? rawBarrioId.trim()
              : null;

      if (estado == null ||
          anticipacion == null ||
          actualizadoEl == null ||
          (rawBarrioId != null && rawBarrioId is! String) ||
          (rawPermisoSolicitado != null && rawPermisoSolicitado is! bool)) {
        await borrar();
        return null;
      }

      if (estado != EstadoConfiguracionLocal.sinConfigurar &&
          barrioId == null) {
        await borrar();
        return null;
      }

      return ConfiguracionRecordatorios(
        estado: estado,
        anticipacion: anticipacion,
        barrioIdVinculado:
            estado == EstadoConfiguracionLocal.sinConfigurar ? null : barrioId,
        actualizadoEl: actualizadoEl,
        permisoSolicitadoPreviamente:
            rawPermisoSolicitado is bool ? rawPermisoSolicitado : false,
      );
    } on Object catch (_) {
      await borrar();
      return null;
    }
  }

  @override
  Future<void> guardar(ConfiguracionRecordatorios configuracion) async {
    final Map<String, Object?> payload = <String, Object?>{
      'estado': configuracion.estado.claveSerializada,
      'minutosAnticipacion': configuracion.anticipacion.minutos,
      'barrioIdVinculado':
          configuracion.estado == EstadoConfiguracionLocal.sinConfigurar
              ? null
              : configuracion.barrioIdVinculado,
      'actualizadoEl': configuracion.actualizadoEl.toUtc().toIso8601String(),
      'permisoSolicitadoPreviamente':
          configuracion.permisoSolicitadoPreviamente,
    };
    await _prefs.setString(clavePreferencia, jsonEncode(payload));
  }

  @override
  Future<void> borrar() async {
    await _prefs.remove(clavePreferencia);
  }
}
