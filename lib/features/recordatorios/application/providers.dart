import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../barrios/application/providers.dart';
import '../data/gestor_permiso_notificaciones_nativo.dart';
import '../data/preferencia_recordatorios_shared_prefs.dart';
import '../data/programador_notificaciones_nativo.dart';
import '../domain/gestor_permiso_notificaciones.dart';
import '../domain/preferencia_recordatorios_store.dart';
import '../domain/programador_notificaciones_locales.dart';

final Provider<PreferenciaRecordatoriosStore>
    preferenciaRecordatoriosStoreProvider =
    Provider<PreferenciaRecordatoriosStore>(
  (Ref ref) => PreferenciaRecordatoriosSharedPrefs(
    prefs: ref.watch(sharedPreferencesProvider),
  ),
);

final Provider<ProgramadorNotificacionesLocales>
    programadorNotificacionesProvider =
    Provider<ProgramadorNotificacionesLocales>(
  (Ref ref) => crearProgramadorNotificacionesPorDefecto(),
);

final Provider<GestorPermisoNotificaciones>
    gestorPermisoNotificacionesProvider = Provider<GestorPermisoNotificaciones>(
  (Ref ref) => crearGestorPermisoPorDefecto(),
);
