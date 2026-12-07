import 'package:cloud_firestore/cloud_firestore.dart';

import '../../barrios/domain/barrio.dart';
import '../domain/hora_minuto.dart';
import '../domain/horario_barrio.dart';
import '../domain/proxima_recoleccion.dart';
import '../domain/turno_recoleccion.dart';

abstract final class HorarioFirestoreMapper {
  static HorarioBarrio? desdeMapa({
    required String id,
    required Map<String, dynamic> datos,
  }) {
    final Object? rawBarrioId = datos['barrioId'];
    final String barrioId =
        (rawBarrioId is String && rawBarrioId.trim().isNotEmpty)
            ? rawBarrioId.trim()
            : id.trim();
    if (barrioId.isEmpty) {
      return null;
    }

    final Object? rawActivo = datos['activo'];
    final bool activo = rawActivo is bool ? rawActivo : false;

    final Object? rawConfirmacion = datos['estadoConfirmacion'];
    final EstadoConfirmacion estadoConfirmacion =
        rawConfirmacion == 'confirmado'
            ? EstadoConfirmacion.confirmado
            : EstadoConfirmacion.noConfirmado;

    final Object? rawFuente = datos['fuente'];
    final String? fuente = (rawFuente is String && rawFuente.trim().isNotEmpty)
        ? rawFuente.trim()
        : null;

    DateTime? actualizadoEl;
    final Object? rawFecha = datos['actualizadoEl'];
    if (rawFecha is Timestamp) {
      actualizadoEl = rawFecha.toDate().toUtc();
    } else if (rawFecha is DateTime) {
      actualizadoEl = rawFecha.toUtc();
    } else if (rawFecha is String) {
      actualizadoEl = DateTime.tryParse(rawFecha)?.toUtc();
    }

    final List<TurnoRecoleccion> turnos = <TurnoRecoleccion>[];
    final Object? rawTurnos = datos['turnos'];
    if (rawTurnos is Iterable<Object?>) {
      for (final Object? item in rawTurnos) {
        final TurnoRecoleccion? turno = _mapearTurno(item);
        if (turno != null) {
          turnos.add(turno);
        }
      }
    }

    return HorarioBarrio(
      barrioId: barrioId,
      turnos: ordenarTurnosSemanal(turnos),
      estadoConfirmacion: estadoConfirmacion,
      fuente: fuente,
      actualizadoEl: actualizadoEl,
      activo: activo,
    );
  }

  static TurnoRecoleccion? _mapearTurno(Object? rawItem) {
    if (rawItem is! Map<Object?, Object?>) {
      return null;
    }

    final Object? rawDia = rawItem['diaSemana'];
    if (rawDia is! int || rawDia < 1 || rawDia > 7) {
      return null;
    }

    final Object? rawInicio = rawItem['horaInicio'];
    final Object? rawFin = rawItem['horaFin'];
    HoraMinuto? horaInicio =
        HoraMinuto.parsear(rawInicio is String ? rawInicio : null);
    HoraMinuto? horaFin = HoraMinuto.parsear(rawFin is String ? rawFin : null);

    // Regla C1: si falta alguno de los extremos o fin < inicio, se descartan ambas horas.
    if (horaInicio == null ||
        horaFin == null ||
        horaFin.enMinutos < horaInicio.enMinutos) {
      horaInicio = null;
      horaFin = null;
    }

    final Object? rawNombreFunda = rawItem['nombreFunda'];
    final String? nombreFunda =
        (rawNombreFunda is String && rawNombreFunda.trim().isNotEmpty)
            ? rawNombreFunda.trim()
            : null;

    final Object? rawClaveColor = rawItem['claveColorFunda'];
    final String? claveColorFunda =
        (rawClaveColor is String && rawClaveColor.trim().isNotEmpty)
            ? rawClaveColor.trim().toLowerCase()
            : null;

    final Object? rawNota = rawItem['nota'];
    final String? nota = (rawNota is String && rawNota.trim().isNotEmpty)
        ? rawNota.trim()
        : null;

    return TurnoRecoleccion(
      diaSemana: rawDia,
      horaInicioEstimada: horaInicio,
      horaFinEstimada: horaFin,
      nombreFunda: nombreFunda,
      claveColorFunda: claveColorFunda,
      nota: nota,
    );
  }
}
