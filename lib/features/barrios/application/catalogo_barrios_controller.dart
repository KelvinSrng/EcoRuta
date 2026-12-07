import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/barrio_consultado.dart';
import '../domain/buscador_barrios.dart';
import '../domain/estado_consulta_barrio.dart';
import 'providers.dart';

class CatalogoBarriosController extends AsyncNotifier<EstadoConsultaBarrio> {
  @override
  Future<EstadoConsultaBarrio> build() {
    return ref.read(catalogoBarriosRepositoryProvider).consultarCatalogo();
  }

  Future<void> reintentar() async {
    state = const AsyncLoading<EstadoConsultaBarrio>();
    state = await AsyncValue.guard<EstadoConsultaBarrio>(
      () => ref.read(catalogoBarriosRepositoryProvider).consultarCatalogo(),
    );
  }
}

final AsyncNotifierProvider<CatalogoBarriosController, EstadoConsultaBarrio>
    catalogoBarriosControllerProvider =
    AsyncNotifierProvider<CatalogoBarriosController, EstadoConsultaBarrio>(
  CatalogoBarriosController.new,
);

class BusquedaBarrioNotifier extends Notifier<String> {
  @override
  String build() => '';

  void actualizar(String texto) {
    state = texto;
  }

  void limpiar() {
    state = '';
  }
}

final NotifierProvider<BusquedaBarrioNotifier, String> busquedaBarrioProvider =
    NotifierProvider<BusquedaBarrioNotifier, String>(
  BusquedaBarrioNotifier.new,
);

final Provider<List<BarrioConsultado>> barriosFiltradosProvider =
    Provider<List<BarrioConsultado>>((Ref ref) {
  final AsyncValue<EstadoConsultaBarrio> catalogoAsync =
      ref.watch(catalogoBarriosControllerProvider);
  final String consulta = ref.watch(busquedaBarrioProvider);

  final EstadoConsultaBarrio? estado = catalogoAsync.valueOrNull;
  if (estado is ConsultaDisponible) {
    return BuscadorBarrios.filtrar(estado.barrios, consulta);
  }
  return const <BarrioConsultado>[];
});
