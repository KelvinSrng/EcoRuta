import '../../barrios/domain/barrio.dart';
import '../../barrios/domain/fiabilidad.dart';
import 'estado_recorrido_oficial.dart';

const Duration umbralVigenciaRecorrido = Duration(hours: 2);
const Duration toleranciaFechaFuturaRecorrido = Duration(minutes: 15);

/// Evalúa la fiabilidad de una publicación municipal de estado del recorrido en
/// tiempo UTC (equivalente a comparar instantes en hora oficial de Loja ECT).
Fiabilidad evaluarFiabilidadRecorrido(
  EstadoRecorridoOficial registro,
  DateTime ahoraUtc,
) {
  final String? fuente = registro.fuente?.trim();
  final DateTime? actualizadoEl = registro.actualizadoEl;

  if (registro.barrioId.trim().isEmpty ||
      registro.estadoOperativo == null ||
      fuente == null ||
      fuente.isEmpty ||
      actualizadoEl == null) {
    return Fiabilidad.incompleto;
  }

  final DateTime ahora = ahoraUtc.toUtc();
  final DateTime actualizado = actualizadoEl.toUtc();

  if (actualizado.isAfter(ahora.add(toleranciaFechaFuturaRecorrido))) {
    return Fiabilidad.incompleto;
  }

  if (registro.estadoConfirmacion != EstadoConfirmacion.confirmado) {
    return Fiabilidad.noConfirmado;
  }

  final DateTime limitePorDefecto = actualizado.add(umbralVigenciaRecorrido);
  final DateTime? validoHasta = registro.validoHasta?.toUtc();
  final DateTime limiteEfectivo =
      (validoHasta != null && validoHasta.isBefore(limitePorDefecto))
          ? validoHasta
          : limitePorDefecto;

  if (ahora.isAfter(limiteEfectivo)) {
    return Fiabilidad.vencido;
  }

  return Fiabilidad.vigente;
}
