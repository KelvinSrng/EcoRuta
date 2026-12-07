import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../barrios/application/providers.dart';
import '../data/recorrido_oficial_firestore.dart';
import '../domain/recorrido_oficial_repository.dart';

final Provider<RecorridoOficialRepository> recorridoOficialRepositoryProvider =
    Provider<RecorridoOficialRepository>(
  (Ref ref) => RecorridoOficialFirestore(
    obtenerFirestore: () => ref.read(firebaseFirestoreProvider),
    reloj: ref.watch(relojProvider),
  ),
);
