import '../../barrios/domain/estado_consulta_barrio.dart';
import 'horario_consultado.dart';

sealed class EstadoHorarioBarrio {
  const EstadoHorarioBarrio();
}

final class HorarioCargando extends EstadoHorarioBarrio {
  const HorarioCargando();
}

final class HorarioDisponible extends EstadoHorarioBarrio {
  const HorarioDisponible({required this.horario});

  final HorarioConsultado horario;
}

final class HorarioSinPublicar extends EstadoHorarioBarrio {
  const HorarioSinPublicar({required this.barrioId});

  final String barrioId;
}

final class HorarioSinConexionSinDatos extends EstadoHorarioBarrio {
  const HorarioSinConexionSinDatos({required this.barrioId});

  final String barrioId;
}

final class HorarioError extends EstadoHorarioBarrio {
  const HorarioError({
    required this.barrioId,
    required this.tipo,
  });

  final String barrioId;
  final TipoError tipo;
}
