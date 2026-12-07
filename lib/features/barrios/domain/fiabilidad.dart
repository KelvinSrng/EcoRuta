import 'barrio.dart';

enum Fiabilidad {
  incompleto,
  noConfirmado,
  vencido,
  vigente,
}

const Duration umbralVigenciaBarrio = Duration(days: 90);
const Duration toleranciaFechaFutura = Duration(days: 1);

Fiabilidad evaluarFiabilidad(Barrio barrio, DateTime ahora) {
  final String? fuente = barrio.fuente?.trim();
  final DateTime? actualizadoEl = barrio.actualizadoEl;

  if (fuente == null || fuente.isEmpty || actualizadoEl == null) {
    return Fiabilidad.incompleto;
  }

  final DateTime ahoraUtc = ahora.toUtc();
  final DateTime actualizadoUtc = actualizadoEl.toUtc();

  if (actualizadoUtc.isAfter(ahoraUtc.add(toleranciaFechaFutura))) {
    return Fiabilidad.incompleto;
  }

  if (barrio.estadoConfirmacion != EstadoConfirmacion.confirmado) {
    return Fiabilidad.noConfirmado;
  }

  if (ahoraUtc.difference(actualizadoUtc) > umbralVigenciaBarrio) {
    return Fiabilidad.vencido;
  }

  return Fiabilidad.vigente;
}
