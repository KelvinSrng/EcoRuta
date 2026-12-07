class PreferenciaBarrioUsuario {
  const PreferenciaBarrioUsuario({
    required this.barrioId,
    required this.nombreRespaldo,
    required this.seleccionadoEl,
  });

  final String barrioId;
  final String nombreRespaldo;
  final DateTime seleccionadoEl;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is PreferenciaBarrioUsuario &&
        other.barrioId == barrioId &&
        other.nombreRespaldo == nombreRespaldo &&
        other.seleccionadoEl == seleccionadoEl;
  }

  @override
  int get hashCode => Object.hash(barrioId, nombreRespaldo, seleccionadoEl);
}
