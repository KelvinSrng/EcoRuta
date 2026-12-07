import '../../barrios/domain/barrio.dart';
import '../../horarios/domain/hora_minuto.dart';

/// Etapas operativas oficiales publicables por el Municipio de Loja para un barrio.
enum EstadoOperativoRecorrido {
  proximoAIniciar,
  enRecorrido,
  completado,
  conNovedad,
  sinSeguimientoEnVivo,
}

/// Representación estrictamente tipada de una estimación horaria de paso.
///
/// Se separa de los campos confirmados para impedir que cualquier ventana o
/// hora estimada se comunique como confirmación garantizada.
class EstimacionPasoCamion {
  const EstimacionPasoCamion({
    required this.horaEstimadaInicio,
    this.horaEstimadaFin,
    this.notaReferencial,
  });

  final HoraMinuto horaEstimadaInicio;
  final HoraMinuto? horaEstimadaFin;
  final String? notaReferencial;
}

/// Publicación oficial de estado del recorrido leída en modo solo lectura.
class EstadoRecorridoOficial {
  const EstadoRecorridoOficial({
    required this.barrioId,
    required this.estadoOperativo,
    required this.estadoConfirmacion,
    required this.fuente,
    required this.actualizadoEl,
    required this.activo,
    this.validoHasta,
    this.tramoActual,
    this.nombreFunda,
    this.claveColorFunda,
    this.estimacionPaso,
  });

  final String barrioId;
  final EstadoOperativoRecorrido? estadoOperativo;
  final EstadoConfirmacion estadoConfirmacion;
  final String? fuente;
  final DateTime? actualizadoEl;
  final DateTime? validoHasta;
  final bool activo;
  final String? tramoActual;
  final String? nombreFunda;
  final String? claveColorFunda;
  final EstimacionPasoCamion? estimacionPaso;
}
