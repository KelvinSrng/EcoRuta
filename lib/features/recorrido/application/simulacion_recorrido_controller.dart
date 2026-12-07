import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fuente_simulacion_demo.dart';
import '../domain/simulacion_recorrido.dart';

typedef TimerSimulacionFactory = Timer Function(
  Duration duracion,
  void Function(Timer) callback,
);

final Provider<TimerSimulacionFactory> timerSimulacionFactoryProvider =
    Provider<TimerSimulacionFactory>(
  (Ref ref) => Timer.periodic,
);

/// Controlador de demostración estrictamente aislado en memoria.
///
/// No importa ni depende de Cloud Firestore, `001` (barrio), `002` (horarios),
/// `003` (guía) ni `004` (recordatorios locales).
class SimulacionRecorridoController
    extends Notifier<EstadoSimulacionRecorrido> {
  static const Duration intervaloPaso = Duration(seconds: 3);

  Timer? _timer;

  @override
  EstadoSimulacionRecorrido build() {
    ref.onDispose(_cancelarTimer);
    return FuenteSimulacionDemo.crearEstadoInicial();
  }

  void iniciar() {
    if (state.estadoReproduccion == EstadoReproduccionSimulacion.enCurso) {
      return;
    }
    _cancelarTimer();
    state = FuenteSimulacionDemo.crearEstadoInicial().copiarCon(
      estadoReproduccion: EstadoReproduccionSimulacion.enCurso,
      indiceEtapaActual: 0,
    );
    _arrancarTimer();
  }

  void pausar() {
    if (state.estadoReproduccion != EstadoReproduccionSimulacion.enCurso) {
      return;
    }
    _cancelarTimer();
    state = state.copiarCon(
      estadoReproduccion: EstadoReproduccionSimulacion.pausado,
    );
  }

  void reanudar() {
    if (state.estadoReproduccion != EstadoReproduccionSimulacion.pausado) {
      return;
    }
    _cancelarTimer();
    state = state.copiarCon(
      estadoReproduccion: EstadoReproduccionSimulacion.enCurso,
    );
    _arrancarTimer();
  }

  void reiniciar() {
    _cancelarTimer();
    state = FuenteSimulacionDemo.crearEstadoInicial();
  }

  void avanzarPaso() {
    if (!state.puedeAvanzar) {
      return;
    }
    _cancelarTimer();
    final int siguiente = state.indiceEtapaActual + 1;
    final bool alcanzoFinal = siguiente >= state.etapas.length - 1;
    final EstadoReproduccionSimulacion nuevoEstado = alcanzoFinal
        ? EstadoReproduccionSimulacion.completado
        : EstadoReproduccionSimulacion.pausado;
    state = state.copiarCon(
      estadoReproduccion: nuevoEstado,
      indiceEtapaActual: siguiente,
    );
  }

  void retrocederPaso() {
    if (!state.puedeRetroceder) {
      return;
    }
    _cancelarTimer();
    final int anterior = state.indiceEtapaActual - 1;
    state = state.copiarCon(
      estadoReproduccion: EstadoReproduccionSimulacion.pausado,
      indiceEtapaActual: anterior,
    );
  }

  void _arrancarTimer() {
    final TimerSimulacionFactory crearTimer =
        ref.read(timerSimulacionFactoryProvider);
    _timer = crearTimer(intervaloPaso, (_) => _tickAutomatico());
  }

  void _tickAutomatico() {
    if (state.estadoReproduccion != EstadoReproduccionSimulacion.enCurso) {
      _cancelarTimer();
      return;
    }
    if (!state.puedeAvanzar) {
      _cancelarTimer();
      state = state.copiarCon(
        estadoReproduccion: EstadoReproduccionSimulacion.completado,
      );
      return;
    }
    final int siguiente = state.indiceEtapaActual + 1;
    if (siguiente >= state.etapas.length - 1) {
      _cancelarTimer();
      state = state.copiarCon(
        estadoReproduccion: EstadoReproduccionSimulacion.completado,
        indiceEtapaActual: siguiente,
      );
      return;
    }
    state = state.copiarCon(
      indiceEtapaActual: siguiente,
    );
  }

  void _cancelarTimer() {
    _timer?.cancel();
    _timer = null;
  }
}

final NotifierProvider<SimulacionRecorridoController, EstadoSimulacionRecorrido>
    simulacionRecorridoControllerProvider =
    NotifierProvider<SimulacionRecorridoController, EstadoSimulacionRecorrido>(
  SimulacionRecorridoController.new,
);
