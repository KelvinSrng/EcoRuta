import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/reloj/reloj.dart';
import '../data/catalogo_barrios_firestore.dart';
import '../data/preferencia_barrio_shared_prefs.dart';
import '../domain/catalogo_barrios_repository.dart';
import '../domain/preferencia_barrio_store.dart';

final Provider<FirebaseFirestore> firebaseFirestoreProvider =
    Provider<FirebaseFirestore>(
  (Ref ref) => FirebaseFirestore.instance,
);

final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>(
  (Ref ref) => throw UnimplementedError(
    'sharedPreferencesProvider debe sobrescribirse en main() o en pruebas.',
  ),
);

final Provider<Reloj> relojProvider = Provider<Reloj>(
  (Ref ref) => const RelojSistema(),
);

final Provider<PreferenciaBarrioStore> preferenciaBarrioStoreProvider =
    Provider<PreferenciaBarrioStore>(
  (Ref ref) => PreferenciaBarrioSharedPrefs(
    prefs: ref.watch(sharedPreferencesProvider),
  ),
);

final Provider<CatalogoBarriosRepository> catalogoBarriosRepositoryProvider =
    Provider<CatalogoBarriosRepository>(
  (Ref ref) => CatalogoBarriosFirestore(
    firestore: ref.watch(firebaseFirestoreProvider),
    reloj: ref.watch(relojProvider),
  ),
);
