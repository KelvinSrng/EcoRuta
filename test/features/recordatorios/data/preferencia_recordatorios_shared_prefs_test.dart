import 'package:ecoruta_loja/features/recordatorios/data/preferencia_recordatorios_shared_prefs.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/anticipacion_recordatorio.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/configuracion_recordatorios.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('retorna null cuando no existe configuración guardada', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final PreferenciaRecordatoriosSharedPrefs store =
        PreferenciaRecordatoriosSharedPrefs(prefs: prefs);

    final ConfiguracionRecordatorios? leida = await store.leer();
    expect(leida, isNull);
  });

  test('persiste y recupera configuración válida incluyendo permisoSolicitado',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final PreferenciaRecordatoriosSharedPrefs store =
        PreferenciaRecordatoriosSharedPrefs(prefs: prefs);

    final ConfiguracionRecordatorios original = ConfiguracionRecordatorios(
      estado: EstadoConfiguracionLocal.activo,
      anticipacion: AnticipacionRecordatorio.h1,
      barrioIdVinculado: 'san-sebastian',
      actualizadoEl: DateTime.utc(2026, 11, 20, 12, 30),
      permisoSolicitadoPreviamente: true,
    );

    await store.guardar(original);
    final ConfiguracionRecordatorios? leida = await store.leer();

    expect(leida, equals(original));
  });

  test('descarta JSON malformado y limpia clave corrupta de forma segura',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PreferenciaRecordatoriosSharedPrefs.clavePreferencia: '{json_invalido',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final PreferenciaRecordatoriosSharedPrefs store =
        PreferenciaRecordatoriosSharedPrefs(prefs: prefs);

    final ConfiguracionRecordatorios? leida = await store.leer();

    expect(leida, isNull);
    expect(
      prefs.containsKey(PreferenciaRecordatoriosSharedPrefs.clavePreferencia),
      isFalse,
    );
  });

  test('descarta registro con minutos de anticipación no permitidos', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PreferenciaRecordatoriosSharedPrefs.clavePreferencia:
          '{"estado":"activo","minutosAnticipacion":45,"barrioIdVinculado":"jipiro","actualizadoEl":"2026-11-20T12:00:00.000Z","permisoSolicitadoPreviamente":true}',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final PreferenciaRecordatoriosSharedPrefs store =
        PreferenciaRecordatoriosSharedPrefs(prefs: prefs);

    final ConfiguracionRecordatorios? leida = await store.leer();

    expect(leida, isNull);
    expect(
      prefs.containsKey(PreferenciaRecordatoriosSharedPrefs.clavePreferencia),
      isFalse,
    );
  });

  test('descarta registro activo o pausado sin barrioIdVinculado', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PreferenciaRecordatoriosSharedPrefs.clavePreferencia:
          '{"estado":"pausado","minutosAnticipacion":30,"barrioIdVinculado":"","actualizadoEl":"2026-11-20T12:00:00.000Z","permisoSolicitadoPreviamente":false}',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final PreferenciaRecordatoriosSharedPrefs store =
        PreferenciaRecordatoriosSharedPrefs(prefs: prefs);

    final ConfiguracionRecordatorios? leida = await store.leer();

    expect(leida, isNull);
    expect(
      prefs.containsKey(PreferenciaRecordatoriosSharedPrefs.clavePreferencia),
      isFalse,
    );
  });
}
