import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/barrio_consultado.dart';
import '../domain/estado_barrio_activo.dart';
import '../domain/estado_consulta_barrio.dart';
import '../domain/preferencia_barrio_store.dart';
import '../domain/preferencia_barrio_usuario.dart';
import 'catalogo_barrios_controller.dart';
import 'providers.dart';

class BarrioActivoController extends AsyncNotifier<EstadoBarrioActivo> {
  bool _guardando = false;

  bool get estaGuardando => _guardando;

  @override
  Future<EstadoBarrioActivo> build() async {
    final PreferenciaBarrioStore store =
        ref.read(preferenciaBarrioStoreProvider);
    final PreferenciaBarrioUsuario? preferencia = await store.leer();
    final AsyncValue<EstadoConsultaBarrio> catalogoAsync =
        ref.watch(catalogoBarriosControllerProvider);

    if (preferencia == null) {
      return const BarrioSinSeleccion();
    }

    if (catalogoAsync.isLoading && !catalogoAsync.hasValue) {
      return BarrioResolviendo(
        barrioId: preferencia.barrioId,
        nombreRespaldo: preferencia.nombreRespaldo,
      );
    }

    if (catalogoAsync.hasError) {
      return BarrioNoVerificable(
        barrioId: preferencia.barrioId,
        nombreRespaldo: preferencia.nombreRespaldo,
      );
    }

    final EstadoConsultaBarrio? estadoCatalogo = catalogoAsync.valueOrNull;
    if (estadoCatalogo == null || estadoCatalogo is ConsultaCargando) {
      return BarrioResolviendo(
        barrioId: preferencia.barrioId,
        nombreRespaldo: preferencia.nombreRespaldo,
      );
    }

    if (estadoCatalogo is ConsultaDisponible) {
      for (final BarrioConsultado item in estadoCatalogo.barrios) {
        if (item.barrio.id == preferencia.barrioId) {
          return BarrioActivo(barrio: item);
        }
      }
      // FR-005a: Si el barrio ya no figura en el catálogo vigente,
      // no se borra la preferencia automáticamente.
      return BarrioYaNoVigente(
        barrioId: preferencia.barrioId,
        nombreRespaldo: preferencia.nombreRespaldo,
      );
    }

    // ConsultaCatalogoVacio, ConsultaSinConexionSinDatos o ConsultaError:
    // se resuelve a NoVerificable conservando la preferencia.
    return BarrioNoVerificable(
      barrioId: preferencia.barrioId,
      nombreRespaldo: preferencia.nombreRespaldo,
    );
  }

  Future<bool> seleccionarBarrio(BarrioConsultado seleccionado) async {
    if (_guardando) {
      return false;
    }
    _guardando = true;
    try {
      final PreferenciaBarrioUsuario preferencia = PreferenciaBarrioUsuario(
        barrioId: seleccionado.barrio.id,
        nombreRespaldo: seleccionado.barrio.nombreOficial,
        seleccionadoEl: ref.read(relojProvider).ahora(),
      );
      await ref.read(preferenciaBarrioStoreProvider).guardar(preferencia);
      state = AsyncData<EstadoBarrioActivo>(BarrioActivo(barrio: seleccionado));
      return true;
    } finally {
      _guardando = false;
    }
  }
}

final AsyncNotifierProvider<BarrioActivoController, EstadoBarrioActivo>
    barrioActivoControllerProvider =
    AsyncNotifierProvider<BarrioActivoController, EstadoBarrioActivo>(
  BarrioActivoController.new,
);
