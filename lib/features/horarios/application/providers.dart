import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../barrios/application/providers.dart';
import '../data/horario_barrios_firestore.dart';
import '../domain/horario_barrios_repository.dart';

final Provider<HorarioBarriosRepository> horarioBarriosRepositoryProvider =
    Provider<HorarioBarriosRepository>(
  (Ref ref) => HorarioBarriosFirestore(
    firestore: ref.watch(firebaseFirestoreProvider),
    reloj: ref.watch(relojProvider),
  ),
);
