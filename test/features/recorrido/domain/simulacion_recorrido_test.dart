import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/recorrido/data/fuente_simulacion_demo.dart';
import 'package:ecoruta_loja/features/recorrido/domain/simulacion_recorrido.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'FuenteSimulacionDemo provee 5 etapas genéricas con etiqueta persistente',
      () {
    final EstadoSimulacionRecorrido inicial =
        FuenteSimulacionDemo.crearEstadoInicial();

    expect(inicial.etiquetaPersistente, TextosEs.simulacionEtiquetaPersistente);
    expect(inicial.avisoAislamiento, TextosEs.simulacionAvisoAislamiento);
    expect(inicial.sectorEjemplo, TextosEs.simulacionSectorEjemplo);
    expect(inicial.estadoReproduccion, EstadoReproduccionSimulacion.listo);
    expect(inicial.indiceEtapaActual, 0);
    expect(inicial.etapas.length, 5);
    expect(inicial.puedeRetroceder, isFalse);
    expect(inicial.puedeAvanzar, isTrue);

    for (int i = 0; i < inicial.etapas.length; i++) {
      final EtapaSimulacionRecorrido etapa = inicial.etapas[i];
      expect(etapa.numeroPaso, i + 1);
      expect(etapa.totalPasos, 5);
      expect(etapa.tituloEtapa.trim(), isNotEmpty);
      expect(etapa.horaIlustrativaEjemplo.toLowerCase(), contains('ejemplo'));
      expect(etapa.mensajeVisualEjemplo.toLowerCase(), contains('simulación'));
    }
  });
}
