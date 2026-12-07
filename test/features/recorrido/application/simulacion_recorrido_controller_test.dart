import 'dart:async';

import 'package:ecoruta_loja/features/recorrido/application/simulacion_recorrido_controller.dart';
import 'package:ecoruta_loja/features/recorrido/domain/simulacion_recorrido.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _TimerFalso implements Timer {
  _TimerFalso(this.onTick);
  final void Function(Timer) onTick;
  bool _activo = true;
  int cancelaciones = 0;

  void dispararTick() {
    if (_activo) {
      onTick(this);
    }
  }

  @override
  void cancel() {
    if (_activo) {
      _activo = false;
      cancelaciones++;
    }
  }

  @override
  bool get isActive => _activo;

  @override
  int get tick => 0;
}

void main() {
  test(
      'ciclo completo: iniciar (ticks 3 s) -> pausar -> reanudar -> completado -> reiniciar',
      () {
    final List<_TimerFalso> timers = <_TimerFalso>[];
    Duration? intervaloRegistrado;

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        timerSimulacionFactoryProvider.overrideWithValue((
          Duration duracion,
          void Function(Timer) callback,
        ) {
          intervaloRegistrado = duracion;
          final _TimerFalso timer = _TimerFalso(callback);
          timers.add(timer);
          return timer;
        }),
      ],
    );
    addTearDown(container.dispose);

    final SimulacionRecorridoController controller =
        container.read(simulacionRecorridoControllerProvider.notifier);

    expect(
      container.read(simulacionRecorridoControllerProvider).estadoReproduccion,
      EstadoReproduccionSimulacion.listo,
    );
    expect(
      container.read(simulacionRecorridoControllerProvider).indiceEtapaActual,
      0,
    );

    controller.iniciar();
    expect(intervaloRegistrado, const Duration(seconds: 3));
    expect(timers.length, 1);
    expect(
      container.read(simulacionRecorridoControllerProvider).estadoReproduccion,
      EstadoReproduccionSimulacion.enCurso,
    );

    // Avanza a paso 2 (índice 1) y paso 3 (índice 2)
    timers.last.dispararTick();
    expect(
      container.read(simulacionRecorridoControllerProvider).indiceEtapaActual,
      1,
    );
    timers.last.dispararTick();
    expect(
      container.read(simulacionRecorridoControllerProvider).indiceEtapaActual,
      2,
    );

    // Pausar mantiene paso 3 y cancela el timer
    controller.pausar();
    expect(timers.last.isActive, isFalse);
    expect(
      container.read(simulacionRecorridoControllerProvider).estadoReproduccion,
      EstadoReproduccionSimulacion.pausado,
    );
    expect(
      container.read(simulacionRecorridoControllerProvider).indiceEtapaActual,
      2,
    );

    // Reanudar crea nuevo timer desde paso 3
    controller.reanudar();
    expect(timers.length, 2);
    expect(
      container.read(simulacionRecorridoControllerProvider).estadoReproduccion,
      EstadoReproduccionSimulacion.enCurso,
    );

    timers.last.dispararTick(); // índice 3 (paso 4)
    timers.last.dispararTick(); // índice 4 (paso 5 -> completado)
    expect(
      container.read(simulacionRecorridoControllerProvider).indiceEtapaActual,
      4,
    );
    expect(
      container.read(simulacionRecorridoControllerProvider).estadoReproduccion,
      EstadoReproduccionSimulacion.completado,
    );
    expect(timers.last.isActive, isFalse);

    // Reiniciar en cualquier momento vuelve limpiamente a listo (paso 1)
    controller.reiniciar();
    expect(
      container.read(simulacionRecorridoControllerProvider).estadoReproduccion,
      EstadoReproduccionSimulacion.listo,
    );
    expect(
      container.read(simulacionRecorridoControllerProvider).indiceEtapaActual,
      0,
    );
  });

  test('toques rápidos repetidos no duplican timers y dispose limpia el activo',
      () {
    final List<_TimerFalso> timers = <_TimerFalso>[];

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        timerSimulacionFactoryProvider.overrideWithValue((
          Duration _,
          void Function(Timer) callback,
        ) {
          final _TimerFalso timer = _TimerFalso(callback);
          timers.add(timer);
          return timer;
        }),
      ],
    );

    final SimulacionRecorridoController controller =
        container.read(simulacionRecorridoControllerProvider.notifier);

    controller.iniciar();
    controller.iniciar(); // Toque repetido ignorado mientras enCurso
    expect(timers.length, 1);

    controller.avanzarPaso();
    expect(
      container.read(simulacionRecorridoControllerProvider).estadoReproduccion,
      EstadoReproduccionSimulacion.pausado,
    );
    expect(timers.last.isActive, isFalse);
    expect(
      container.read(simulacionRecorridoControllerProvider).indiceEtapaActual,
      1,
    );

    controller.reanudar();
    expect(timers.length, 2);
    expect(timers.last.isActive, isTrue);

    container.dispose();
    expect(timers.last.isActive, isFalse);
  });
}
