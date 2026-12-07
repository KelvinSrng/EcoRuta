import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../barrios/application/barrio_activo_controller.dart';
import '../../barrios/domain/estado_barrio_activo.dart';
import '../../horarios/application/horario_barrio_controller.dart';
import '../../horarios/domain/estado_horario_barrio.dart';
import '../../horarios/domain/horario_consultado.dart';
import '../domain/consulta_estado_recorrido.dart';
import 'providers.dart';

class RecorridoOficialController
    extends AsyncNotifier<EstadoConsultaRecorrido> {
  int _solicitudActiva = 0;
  String? _cacheBarrioId;
  EstadoConsultaRecorrido? _cacheResultado;

  @override
  Future<EstadoConsultaRecorrido> build() async {
    final AsyncValue<EstadoBarrioActivo> activoAsync =
        ref.watch(barrioActivoControllerProvider);
    final AsyncValue<EstadoHorarioBarrio> horarioAsync =
        ref.watch(horarioBarrioControllerProvider);

    final HorarioConsultado? horarioApoyo = switch (horarioAsync.valueOrNull) {
      HorarioDisponible(:final HorarioConsultado horario) => horario,
      _ => null,
    };

    if (activoAsync.isLoading && !activoAsync.hasValue) {
      _limpiarCache();
      return const RecorridoCargando();
    }

    if (activoAsync.hasError) {
      _limpiarCache();
      return const RecorridoSinBarrioActivo(
        motivo: MotivoSinBarrioRecorrido.noVerificable,
      );
    }

    final EstadoBarrioActivo? activo = activoAsync.valueOrNull;
    switch (activo) {
      case null:
      case BarrioResolviendo():
        _limpiarCache();
        return const RecorridoCargando();
      case BarrioSinSeleccion():
        _limpiarCache();
        return const RecorridoSinBarrioActivo(
          motivo: MotivoSinBarrioRecorrido.sinSeleccion,
        );
      case BarrioYaNoVigente(:final String nombreRespaldo):
        _limpiarCache();
        return RecorridoSinBarrioActivo(
          motivo: MotivoSinBarrioRecorrido.yaNoVigente,
          nombreRespaldo: nombreRespaldo,
        );
      case BarrioNoVerificable(:final String nombreRespaldo):
        _limpiarCache();
        return RecorridoSinBarrioActivo(
          motivo: MotivoSinBarrioRecorrido.noVerificable,
          nombreRespaldo: nombreRespaldo,
        );
      case BarrioActivo(:final barrio):
        final String barrioId = barrio.barrio.id;
        final String nombreBarrio = barrio.barrio.nombreOficial;

        if (_cacheBarrioId == barrioId && _cacheResultado != null) {
          return _adjuntarHorario(_cacheResultado!, horarioApoyo);
        }

        final int ticket = ++_solicitudActiva;
        final EstadoConsultaRecorrido resultado = await ref
            .read(recorridoOficialRepositoryProvider)
            .consultarPorBarrio(
              barrioId: barrioId,
              nombreBarrio: nombreBarrio,
            );

        if (ticket != _solicitudActiva) {
          return const RecorridoCargando();
        }

        _cacheBarrioId = barrioId;
        _cacheResultado = resultado;
        return _adjuntarHorario(resultado, horarioApoyo);
    }
  }

  Future<void> reintentar() async {
    final EstadoBarrioActivo? activo =
        ref.read(barrioActivoControllerProvider).valueOrNull;
    if (activo is! BarrioActivo) {
      ref.invalidate(barrioActivoControllerProvider);
      return;
    }

    final String barrioId = activo.barrio.barrio.id;
    final String nombreBarrio = activo.barrio.barrio.nombreOficial;
    final HorarioConsultado? horarioApoyo =
        switch (ref.read(horarioBarrioControllerProvider).valueOrNull) {
      HorarioDisponible(:final HorarioConsultado horario) => horario,
      _ => null,
    };

    final int ticket = ++_solicitudActiva;
    _cacheBarrioId = null;
    _cacheResultado = null;
    state = const AsyncLoading<EstadoConsultaRecorrido>();

    final EstadoConsultaRecorrido resultado =
        await ref.read(recorridoOficialRepositoryProvider).consultarPorBarrio(
              barrioId: barrioId,
              nombreBarrio: nombreBarrio,
            );
    if (ticket != _solicitudActiva) {
      return;
    }
    _cacheBarrioId = barrioId;
    _cacheResultado = resultado;
    state = AsyncData<EstadoConsultaRecorrido>(
      _adjuntarHorario(resultado, horarioApoyo),
    );
  }

  void _limpiarCache() {
    _solicitudActiva++;
    _cacheBarrioId = null;
    _cacheResultado = null;
  }

  EstadoConsultaRecorrido _adjuntarHorario(
    EstadoConsultaRecorrido base,
    HorarioConsultado? horarioApoyo,
  ) {
    return switch (base) {
      RecorridoPublicadoDisponible() => RecorridoPublicadoDisponible(
          publicacion: base.publicacion,
          nombreBarrio: base.nombreBarrio,
          horarioApoyo: horarioApoyo,
        ),
      RecorridoSinSeguimientoPublicado() => RecorridoSinSeguimientoPublicado(
          barrioId: base.barrioId,
          nombreBarrio: base.nombreBarrio,
          origenPublicacion: base.origenPublicacion,
          fiabilidadPublicacion: base.fiabilidadPublicacion,
          fuentePublicacion: base.fuentePublicacion,
          actualizadoElPublicacion: base.actualizadoElPublicacion,
          horarioApoyo: horarioApoyo,
        ),
      RecorridoSinConexionSinDatos() => RecorridoSinConexionSinDatos(
          barrioId: base.barrioId,
          horarioApoyo: horarioApoyo,
        ),
      RecorridoError() => RecorridoError(
          barrioId: base.barrioId,
          mensajeServicioAgotado: base.mensajeServicioAgotado,
          horarioApoyo: horarioApoyo,
        ),
      RecorridoCargando() || RecorridoSinBarrioActivo() => base,
    };
  }
}

final AsyncNotifierProvider<RecorridoOficialController, EstadoConsultaRecorrido>
    recorridoOficialControllerProvider =
    AsyncNotifierProvider<RecorridoOficialController, EstadoConsultaRecorrido>(
  RecorridoOficialController.new,
);
