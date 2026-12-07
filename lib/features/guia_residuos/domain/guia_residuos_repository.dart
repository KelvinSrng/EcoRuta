import 'estado_guia_residuos.dart';

abstract interface class GuiaResiduosRepository {
  Future<EstadoGuiaResiduos> consultarGuia();
}
