import '../../../core/textos/textos_es.dart';
import '../domain/simulacion_recorrido.dart';

/// Fuente de demostración completamente aislada en memoria.
///
/// Provee un escenario genérico e ilustrativo de 5 etapas independiente de
/// cualquier barrio real (`001`) o calendario municipal (`002`).
abstract final class FuenteSimulacionDemo {
  static const List<EtapaSimulacionRecorrido> etapasDemo =
      <EtapaSimulacionRecorrido>[
    EtapaSimulacionRecorrido(
      numeroPaso: 1,
      totalPasos: 5,
      tituloEtapa: 'Preparación de funda en casa (Ejemplo)',
      descripcionCiudadana:
          'Ejemplo ilustrativo: antes del inicio de ruta, se alista la funda correspondiente en el Sector de ejemplo.',
      horaIlustrativaEjemplo: 'Ejemplo ilustrativo: 07:00',
      nombreFundaEjemplo: 'Funda verde de ejemplo (orgánicos)',
      claveColorFundaEjemplo: 'verde',
      mensajeVisualEjemplo:
          'Simulación paso 1: ejemplo de preparación previa (no es alerta del teléfono).',
    ),
    EtapaSimulacionRecorrido(
      numeroPaso: 2,
      totalPasos: 5,
      tituloEtapa: 'Salida desde estación municipal (Ejemplo)',
      descripcionCiudadana:
          'Ejemplo ilustrativo: el camión demostrativo inicia su ruta hacia las vías principales del Sector de ejemplo.',
      horaIlustrativaEjemplo: 'Ejemplo ilustrativo: 07:15',
      nombreFundaEjemplo: 'Funda verde de ejemplo (orgánicos)',
      claveColorFundaEjemplo: 'verde',
      mensajeVisualEjemplo:
          'Simulación paso 2: recorrido demostrativo en camino (no es rastreo GPS real).',
    ),
    EtapaSimulacionRecorrido(
      numeroPaso: 3,
      totalPasos: 5,
      tituloEtapa: 'Recolección en vías principales (Ejemplo)',
      descripcionCiudadana:
          'Ejemplo ilustrativo: el camión recolector de muestra avanza recogiendo residuos en las calles centrales del Sector de ejemplo.',
      horaIlustrativaEjemplo: 'Ejemplo ilustrativo: 07:35',
      nombreFundaEjemplo: 'Funda verde de ejemplo (orgánicos)',
      claveColorFundaEjemplo: 'verde',
      mensajeVisualEjemplo:
          'Simulación paso 3: recolección ilustrativa en progreso dentro del ejemplo.',
    ),
    EtapaSimulacionRecorrido(
      numeroPaso: 4,
      totalPasos: 5,
      tituloEtapa: 'Cobertura de últimas cuadras (Ejemplo)',
      descripcionCiudadana:
          'Ejemplo ilustrativo: la unidad de ejemplo completa el último tramo de recolección antes de salir del sector.',
      horaIlustrativaEjemplo: 'Ejemplo ilustrativo: 07:55',
      nombreFundaEjemplo: 'Funda verde de ejemplo (orgánicos)',
      claveColorFundaEjemplo: 'verde',
      mensajeVisualEjemplo:
          'Simulación paso 4: tramo final ilustrativo (dato ficticio de demostración).',
    ),
    EtapaSimulacionRecorrido(
      numeroPaso: 5,
      totalPasos: 5,
      tituloEtapa: 'Recorrido demostrativo completado (Ejemplo)',
      descripcionCiudadana:
          'Ejemplo ilustrativo: finalizó el recorrido de demostración. Puedes reiniciarlo en cualquier momento sin afectar datos reales.',
      horaIlustrativaEjemplo: 'Ejemplo ilustrativo: 08:15',
      nombreFundaEjemplo: 'Funda verde de ejemplo (orgánicos)',
      claveColorFundaEjemplo: 'verde',
      mensajeVisualEjemplo:
          'Simulación paso 5: ejemplo completado de forma aislada.',
    ),
  ];

  static EstadoSimulacionRecorrido crearEstadoInicial() {
    return EstadoSimulacionRecorrido(
      etiquetaPersistente: TextosEs.simulacionEtiquetaPersistente,
      avisoAislamiento: TextosEs.simulacionAvisoAislamiento,
      sectorEjemplo: TextosEs.simulacionSectorEjemplo,
      estadoReproduccion: EstadoReproduccionSimulacion.listo,
      indiceEtapaActual: 0,
      etapas: etapasDemo,
    );
  }
}
