import 'estado_consulta_barrio.dart';

abstract interface class CatalogoBarriosRepository {
  Future<EstadoConsultaBarrio> consultarCatalogo();
}
