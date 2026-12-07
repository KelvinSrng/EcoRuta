import '../../barrios/domain/fiabilidad.dart';
import '../../barrios/domain/origen_dato.dart';
import '../../horarios/domain/horario_consultado.dart';
import 'estado_recorrido_oficial.dart';

enum MotivoSinBarrioRecorrido {
  sinSeleccion,
  yaNoVigente,
  noVerificable,
}

/// Publicación oficial verificada con procedencia (`OrigenDato`) y frescura (`Fiabilidad`).
class PublicacionRecorridoVerificada {
  const PublicacionRecorridoVerificada({
    required this.datos,
    required this.origen,
    required this.fiabilidad,
  });

  final EstadoRecorridoOficial datos;
  final OrigenDato origen;
  final Fiabilidad fiabilidad;
}

/// Estado completo de la consulta oficial del recorrido, separado en tiempo de
/// compilación de cualquier dato o estado de simulación.
sealed class EstadoConsultaRecorrido {
  const EstadoConsultaRecorrido();
}

class RecorridoCargando extends EstadoConsultaRecorrido {
  const RecorridoCargando();
}

class RecorridoSinBarrioActivo extends EstadoConsultaRecorrido {
  const RecorridoSinBarrioActivo({
    required this.motivo,
    this.nombreRespaldo,
  });

  final MotivoSinBarrioRecorrido motivo;
  final String? nombreRespaldo;
}

class RecorridoSinSeguimientoPublicado extends EstadoConsultaRecorrido {
  const RecorridoSinSeguimientoPublicado({
    required this.barrioId,
    required this.nombreBarrio,
    this.origenPublicacion,
    this.fiabilidadPublicacion,
    this.fuentePublicacion,
    this.actualizadoElPublicacion,
    this.horarioApoyo,
  });

  final String barrioId;
  final String nombreBarrio;
  final OrigenDato? origenPublicacion;
  final Fiabilidad? fiabilidadPublicacion;
  final String? fuentePublicacion;
  final DateTime? actualizadoElPublicacion;
  final HorarioConsultado? horarioApoyo;
}

class RecorridoSinConexionSinDatos extends EstadoConsultaRecorrido {
  const RecorridoSinConexionSinDatos({
    required this.barrioId,
    this.horarioApoyo,
  });

  final String barrioId;
  final HorarioConsultado? horarioApoyo;
}

class RecorridoError extends EstadoConsultaRecorrido {
  const RecorridoError({
    required this.barrioId,
    required this.mensajeServicioAgotado,
    this.horarioApoyo,
  });

  final String barrioId;
  final bool mensajeServicioAgotado;
  final HorarioConsultado? horarioApoyo;
}

class RecorridoPublicadoDisponible extends EstadoConsultaRecorrido {
  const RecorridoPublicadoDisponible({
    required this.publicacion,
    required this.nombreBarrio,
    this.horarioApoyo,
  });

  final PublicacionRecorridoVerificada publicacion;
  final String nombreBarrio;
  final HorarioConsultado? horarioApoyo;
}
