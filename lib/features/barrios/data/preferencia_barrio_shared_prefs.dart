import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/preferencia_barrio_store.dart';
import '../domain/preferencia_barrio_usuario.dart';

class PreferenciaBarrioSharedPrefs implements PreferenciaBarrioStore {
  PreferenciaBarrioSharedPrefs({required SharedPreferences prefs})
      : _prefs = prefs;

  static const String clavePreferencia = 'ecoruta.barrio_activo.v1';

  final SharedPreferences _prefs;

  @override
  Future<PreferenciaBarrioUsuario?> leer() async {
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

      final Object? rawId = decodificado['barrioId'];
      final Object? rawNombre = decodificado['nombreRespaldo'];
      final Object? rawFecha = decodificado['seleccionadoEl'];

      if (rawId is! String || rawId.trim().isEmpty) {
        await borrar();
        return null;
      }

      final String nombreRespaldo =
          (rawNombre is String && rawNombre.trim().isNotEmpty)
              ? rawNombre.trim()
              : rawId.trim();

      DateTime? seleccionadoEl;
      if (rawFecha is String) {
        seleccionadoEl = DateTime.tryParse(rawFecha)?.toUtc();
      }
      if (seleccionadoEl == null) {
        await borrar();
        return null;
      }

      return PreferenciaBarrioUsuario(
        barrioId: rawId.trim(),
        nombreRespaldo: nombreRespaldo,
        seleccionadoEl: seleccionadoEl,
      );
    } on Object catch (_) {
      await borrar();
      return null;
    }
  }

  @override
  Future<void> guardar(PreferenciaBarrioUsuario preferencia) async {
    final Map<String, String> payload = <String, String>{
      'barrioId': preferencia.barrioId,
      'nombreRespaldo': preferencia.nombreRespaldo,
      'seleccionadoEl': preferencia.seleccionadoEl.toUtc().toIso8601String(),
    };
    await _prefs.setString(clavePreferencia, jsonEncode(payload));
  }

  @override
  Future<void> borrar() async {
    await _prefs.remove(clavePreferencia);
  }
}
