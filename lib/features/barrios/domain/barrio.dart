enum EstadoConfirmacion {
  confirmado,
  noConfirmado,
}

class Barrio {
  const Barrio({
    required this.id,
    required this.nombreOficial,
    this.parroquia,
    this.nombresAlternativos = const <String>[],
    required this.estadoConfirmacion,
    this.fuente,
    this.actualizadoEl,
    required this.activo,
  });

  final String id;
  final String nombreOficial;
  final String? parroquia;
  final List<String> nombresAlternativos;
  final EstadoConfirmacion estadoConfirmacion;
  final String? fuente;
  final DateTime? actualizadoEl;
  final bool activo;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Barrio) {
      return false;
    }
    if (nombresAlternativos.length != other.nombresAlternativos.length) {
      return false;
    }
    for (int i = 0; i < nombresAlternativos.length; i++) {
      if (nombresAlternativos[i] != other.nombresAlternativos[i]) {
        return false;
      }
    }
    return id == other.id &&
        nombreOficial == other.nombreOficial &&
        parroquia == other.parroquia &&
        estadoConfirmacion == other.estadoConfirmacion &&
        fuente == other.fuente &&
        actualizadoEl == other.actualizadoEl &&
        activo == other.activo;
  }

  @override
  int get hashCode => Object.hash(
        id,
        nombreOficial,
        parroquia,
        Object.hashAll(nombresAlternativos),
        estadoConfirmacion,
        fuente,
        actualizadoEl,
        activo,
      );
}
