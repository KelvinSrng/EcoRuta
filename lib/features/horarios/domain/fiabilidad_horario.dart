import '../../barrios/domain/barrio.dart';
import '../../barrios/domain/fiabilidad.dart';
import 'horario_barrio.dart';
import 'turno_recoleccion.dart';

const Duration umbralVigenciaHorario = Duration(days: 30);
const Duration toleranciaFechaFuturaHorario = Duration(days: 1);

Fiabilidad evaluarFiabilidadHorario(HorarioBarrio horario, DateTime ahoraUtc) {
  final String? fuente = horario.fuente?.trim();
  final DateTime? actualizadoEl = horario.actualizadoEl;

  if (fuente == null ||
      fuente.isEmpty ||
      actualizadoEl == null ||
      horario.turnos.isEmpty) {
    return Fiabilidad.incompleto;
  }

  final DateTime ahora = ahoraUtc.toUtc();
  final DateTime actualizado = actualizadoEl.toUtc();

  if (actualizado.isAfter(ahora.add(toleranciaFechaFuturaHorario))) {
    return Fiabilidad.incompleto;
  }

  for (final TurnoRecoleccion turno in horario.turnos) {
    if (!turno.tieneFunda || !turno.tieneVentanaHoraria) {
      return Fiabilidad.incompleto;
    }
  }

  if (horario.estadoConfirmacion != EstadoConfirmacion.confirmado) {
    return Fiabilidad.noConfirmado;
  }

  if (ahora.difference(actualizado) > umbralVigenciaHorario) {
    return Fiabilidad.vencido;
  }

  return Fiabilidad.vigente;
}
