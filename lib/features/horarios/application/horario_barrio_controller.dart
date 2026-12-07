import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../barrios/application/barrio_activo_controller.dart';
import '../../barrios/domain/estado_barrio_activo.dart';
import '../domain/estado_horario_barrio.dart';
import 'providers.dart';

class HorarioBarrioController extends AsyncNotifier<EstadoHorarioBarrio> {
  int _solicitudActiva = 0;

  @override
  Future<EstadoHorarioBarrio> build() async {
    final AsyncValue<EstadoBarrioActivo> activoAsync =
        ref.watch(barrioActivoControllerProvider);

    final EstadoBarrioActivo? activo = activoAsync.valueOrNull;
    if (activo is! BarrioActivo) {
      _solicitudActiva++;
      return const HorarioCargando();
    }

    final String barrioId = activo.barrio.barrio.id;
    final int ticket = ++_solicitudActiva;
    final EstadoHorarioBarrio resultado = await ref
        .read(horarioBarriosRepositoryProvider)
        .consultarPorBarrio(barrioId);
    if (ticket != _solicitudActiva) {
      return const HorarioCargando();
    }
    return resultado;
  }

  Future<void> reintentar() async {
    final EstadoBarrioActivo? activo =
        ref.read(barrioActivoControllerProvider).valueOrNull;
    if (activo is! BarrioActivo) {
      return;
    }

    final String barrioId = activo.barrio.barrio.id;
    final int ticket = ++_solicitudActiva;
    state = const AsyncLoading<EstadoHorarioBarrio>();
    final EstadoHorarioBarrio resultado = await ref
        .read(horarioBarriosRepositoryProvider)
        .consultarPorBarrio(barrioId);
    if (ticket != _solicitudActiva) {
      return;
    }
    state = AsyncData<EstadoHorarioBarrio>(resultado);
  }
}

final AsyncNotifierProvider<HorarioBarrioController, EstadoHorarioBarrio>
    horarioBarrioControllerProvider =
    AsyncNotifierProvider<HorarioBarrioController, EstadoHorarioBarrio>(
  HorarioBarrioController.new,
);
