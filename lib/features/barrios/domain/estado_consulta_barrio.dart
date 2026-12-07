import 'barrio_consultado.dart';
import 'origen_dato.dart';

enum TipoError {
  tiempoAgotado,
  servicio,
}

sealed class EstadoConsultaBarrio {
  const EstadoConsultaBarrio();
}

final class ConsultaCargando extends EstadoConsultaBarrio {
  const ConsultaCargando();
}

final class ConsultaDisponible extends EstadoConsultaBarrio {
  const ConsultaDisponible({
    required this.barrios,
    required this.origen,
  });

  final List<BarrioConsultado> barrios;
  final OrigenDato origen;
}

final class ConsultaCatalogoVacio extends EstadoConsultaBarrio {
  const ConsultaCatalogoVacio({required this.origen});

  final OrigenDato origen;
}

final class ConsultaSinConexionSinDatos extends EstadoConsultaBarrio {
  const ConsultaSinConexionSinDatos();
}

final class ConsultaError extends EstadoConsultaBarrio {
  const ConsultaError({required this.tipo});

  final TipoError tipo;
}
