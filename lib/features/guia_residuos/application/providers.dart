import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../barrios/application/providers.dart';
import '../data/catalogo_guia_firestore.dart';
import '../domain/guia_residuos_repository.dart';

final Provider<GuiaResiduosRepository> guiaResiduosRepositoryProvider =
    Provider<GuiaResiduosRepository>(
  (Ref ref) => CatalogoGuiaFirestore(
    firestore: ref.watch(firebaseFirestoreProvider),
    reloj: ref.watch(relojProvider),
  ),
);
