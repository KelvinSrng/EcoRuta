import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/buscador_residuos.dart';
import '../domain/estado_guia_residuos.dart';
import '../domain/residuo_clasificado.dart';
import 'providers.dart';

class GuiaResiduosController extends AsyncNotifier<EstadoGuiaResiduos> {
  @override
  Future<EstadoGuiaResiduos> build() {
    return ref.read(guiaResiduosRepositoryProvider).consultarGuia();
  }

  Future<void> reintentar() async {
    state = const AsyncLoading<EstadoGuiaResiduos>();
    state = await AsyncValue.guard<EstadoGuiaResiduos>(
      () => ref.read(guiaResiduosRepositoryProvider).consultarGuia(),
    );
  }
}

final AsyncNotifierProvider<GuiaResiduosController, EstadoGuiaResiduos>
    guiaResiduosControllerProvider =
    AsyncNotifierProvider<GuiaResiduosController, EstadoGuiaResiduos>(
  GuiaResiduosController.new,
);

class BusquedaResiduoNotifier extends Notifier<String> {
  @override
  String build() => '';

  void actualizar(String texto) {
    state = texto;
  }

  void limpiar() {
    state = '';
  }
}

final NotifierProvider<BusquedaResiduoNotifier, String>
    busquedaResiduoProvider = NotifierProvider<BusquedaResiduoNotifier, String>(
  BusquedaResiduoNotifier.new,
);

final Provider<List<ResiduoConsultado>> residuosFiltradosProvider =
    Provider<List<ResiduoConsultado>>((Ref ref) {
  final AsyncValue<EstadoGuiaResiduos> guiaAsync =
      ref.watch(guiaResiduosControllerProvider);
  final String consulta = ref.watch(busquedaResiduoProvider);

  final EstadoGuiaResiduos? estado = guiaAsync.valueOrNull;
  if (estado is GuiaDisponible) {
    return BuscadorResiduos.filtrar(estado.guia.residuos, consulta);
  }
  return const <ResiduoConsultado>[];
});
