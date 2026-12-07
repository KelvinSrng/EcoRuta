import 'dart:convert';

import 'package:ecoruta_loja/features/barrios/data/preferencia_barrio_shared_prefs.dart';
import 'package:ecoruta_loja/features/barrios/domain/preferencia_barrio_usuario.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PreferenciaBarrioSharedPrefs', () {
    test('devuelve null cuando no existe preferencia guardada', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreferenciaBarrioSharedPrefs store =
          PreferenciaBarrioSharedPrefs(prefs: prefs);

      expect(await store.leer(), isNull);
    });

    test('guarda y lee exactamente los tres campos permitidos sin PII',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreferenciaBarrioSharedPrefs store =
          PreferenciaBarrioSharedPrefs(prefs: prefs);
      final DateTime fecha = DateTime.utc(2026, 11, 26, 18, 30);

      await store.guardar(
        PreferenciaBarrioUsuario(
          barrioId: 'san-sebastian',
          nombreRespaldo: 'San Sebastián',
          seleccionadoEl: fecha,
        ),
      );

      final String? raw =
          prefs.getString(PreferenciaBarrioSharedPrefs.clavePreferencia);
      expect(raw, isNotNull);
      final Map<String, Object?> decodificado =
          jsonDecode(raw!) as Map<String, Object?>;
      expect(
        decodificado.keys.toSet(),
        <String>{'barrioId', 'nombreRespaldo', 'seleccionadoEl'},
      );

      final PreferenciaBarrioUsuario? leida = await store.leer();
      expect(leida, isNotNull);
      expect(leida!.barrioId, 'san-sebastian');
      expect(leida.nombreRespaldo, 'San Sebastián');
      expect(leida.seleccionadoEl, fecha);
    });

    test('borra la clave y devuelve null si el JSON está corrupto o incompleto',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PreferenciaBarrioSharedPrefs.clavePreferencia: '{json-corrupto',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreferenciaBarrioSharedPrefs store =
          PreferenciaBarrioSharedPrefs(prefs: prefs);

      expect(await store.leer(), isNull);
      expect(
        prefs.containsKey(PreferenciaBarrioSharedPrefs.clavePreferencia),
        isFalse,
      );

      await prefs.setString(
        PreferenciaBarrioSharedPrefs.clavePreferencia,
        '{"nombreRespaldo":"Solo nombre"}',
      );
      expect(await store.leer(), isNull);
      expect(
        prefs.containsKey(PreferenciaBarrioSharedPrefs.clavePreferencia),
        isFalse,
      );
    });

    test('borrar elimina la clave almacenada', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PreferenciaBarrioSharedPrefs.clavePreferencia:
            '{"barrioId":"jipiro","nombreRespaldo":"Jipiro","seleccionadoEl":"2026-11-26T18:30:00.000Z"}',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreferenciaBarrioSharedPrefs store =
          PreferenciaBarrioSharedPrefs(prefs: prefs);

      await store.borrar();
      expect(await store.leer(), isNull);
    });
  });
}
