import 'consulta_estado_recorrido.dart';

/// Contrato de solo lectura para consultar el estado oficial publicado del
/// recorrido del camión recolector por identificador de barrio.
abstract interface class RecorridoOficialRepository {
  Future<EstadoConsultaRecorrido> consultarPorBarrio({
    required String barrioId,
    required String nombreBarrio,
  });
}
