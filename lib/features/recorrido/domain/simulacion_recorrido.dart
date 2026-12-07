/// Estado de reproducción de la simulación interactiva en memoria.
enum EstadoReproduccionSimulacion {
  listo,
  enCurso,
  pausado,
  completado,
}

/// Etapa ilustrativa aislada del recorrido demostrativo paso a paso.
///
/// Esta clase es estructuralmente incompatible con [EstadoRecorridoOficial] y
/// nunca debe utilizarse para representar cobertura municipal real.
class EtapaSimulacionRecorrido {
  const EtapaSimulacionRecorrido({
    required this.numeroPaso,
    required this.totalPasos,
    required this.tituloEtapa,
    required this.descripcionCiudadana,
    required this.horaIlustrativaEjemplo,
    required this.nombreFundaEjemplo,
    required this.claveColorFundaEjemplo,
    required this.mensajeVisualEjemplo,
  });

  final int numeroPaso;
  final int totalPasos;
  final String tituloEtapa;
  final String descripcionCiudadana;
  final String horaIlustrativaEjemplo;
  final String nombreFundaEjemplo;
  final String claveColorFundaEjemplo;
  final String mensajeVisualEjemplo;
}

/// Estado inmutable de la simulación demostrativa aislada en memoria.
class EstadoSimulacionRecorrido {
  EstadoSimulacionRecorrido({
    required this.etiquetaPersistente,
    required this.avisoAislamiento,
    required this.sectorEjemplo,
    required this.estadoReproduccion,
    required this.indiceEtapaActual,
    required this.etapas,
  }) : assert(
          indiceEtapaActual >= 0 && indiceEtapaActual < etapas.length,
          'indiceEtapaActual debe estar dentro de etapas',
        );

  final String etiquetaPersistente;
  final String avisoAislamiento;
  final String sectorEjemplo;
  final EstadoReproduccionSimulacion estadoReproduccion;
  final int indiceEtapaActual;
  final List<EtapaSimulacionRecorrido> etapas;

  EtapaSimulacionRecorrido get etapaActual => etapas[indiceEtapaActual];

  bool get puedeRetroceder => indiceEtapaActual > 0;

  bool get puedeAvanzar => indiceEtapaActual < etapas.length - 1;

  EstadoSimulacionRecorrido copiarCon({
    EstadoReproduccionSimulacion? estadoReproduccion,
    int? indiceEtapaActual,
  }) {
    return EstadoSimulacionRecorrido(
      etiquetaPersistente: etiquetaPersistente,
      avisoAislamiento: avisoAislamiento,
      sectorEjemplo: sectorEjemplo,
      estadoReproduccion: estadoReproduccion ?? this.estadoReproduccion,
      indiceEtapaActual: indiceEtapaActual ?? this.indiceEtapaActual,
      etapas: etapas,
    );
  }
}
