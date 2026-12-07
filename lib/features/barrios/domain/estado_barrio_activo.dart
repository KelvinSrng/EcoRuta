import 'barrio_consultado.dart';

sealed class EstadoBarrioActivo {
  const EstadoBarrioActivo();
}

final class BarrioSinSeleccion extends EstadoBarrioActivo {
  const BarrioSinSeleccion();
}

final class BarrioResolviendo extends EstadoBarrioActivo {
  const BarrioResolviendo({
    required this.barrioId,
    required this.nombreRespaldo,
  });

  final String barrioId;
  final String nombreRespaldo;
}

final class BarrioActivo extends EstadoBarrioActivo {
  const BarrioActivo({required this.barrio});

  final BarrioConsultado barrio;
}

final class BarrioYaNoVigente extends EstadoBarrioActivo {
  const BarrioYaNoVigente({
    required this.barrioId,
    required this.nombreRespaldo,
  });

  final String barrioId;
  final String nombreRespaldo;
}

final class BarrioNoVerificable extends EstadoBarrioActivo {
  const BarrioNoVerificable({
    required this.barrioId,
    required this.nombreRespaldo,
  });

  final String barrioId;
  final String nombreRespaldo;
}
