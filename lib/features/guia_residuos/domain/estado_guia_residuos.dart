import '../../barrios/domain/estado_consulta_barrio.dart';
import '../../barrios/domain/origen_dato.dart';
import 'guia_consultada.dart';

sealed class EstadoGuiaResiduos {
  const EstadoGuiaResiduos();
}

class GuiaCargando extends EstadoGuiaResiduos {
  const GuiaCargando();
}

class GuiaDisponible extends EstadoGuiaResiduos {
  const GuiaDisponible({required this.guia});
  final GuiaConsultada guia;
}

class GuiaCatalogoVacio extends EstadoGuiaResiduos {
  const GuiaCatalogoVacio({required this.origen});
  final OrigenDato origen;
}

class GuiaSinConexionSinDatos extends EstadoGuiaResiduos {
  const GuiaSinConexionSinDatos();
}

class GuiaError extends EstadoGuiaResiduos {
  const GuiaError({required this.tipo});
  final TipoError tipo;
}
