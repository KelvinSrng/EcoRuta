import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/barrio.dart';

abstract final class BarrioFirestoreMapper {
  static Barrio? desdeMapa({
    required String id,
    required Map<String, dynamic> datos,
  }) {
    final String idLimpio = id.trim();
    if (idLimpio.isEmpty) {
      return null;
    }

    final Object? rawNombre = datos['nombreOficial'];
    if (rawNombre is! String || rawNombre.trim().isEmpty) {
      return null;
    }

    final Object? rawParroquia = datos['parroquia'];
    final String? parroquia =
        (rawParroquia is String && rawParroquia.trim().isNotEmpty)
            ? rawParroquia.trim()
            : null;

    final List<String> nombresAlternativos = <String>[];
    final Object? rawAlternativos = datos['nombresAlternativos'];
    if (rawAlternativos is Iterable<Object?>) {
      for (final Object? item in rawAlternativos) {
        if (item is String && item.trim().isNotEmpty) {
          nombresAlternativos.add(item.trim());
        }
      }
    }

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

    final Object? rawActivo = datos['activo'];
    final bool activo = rawActivo is bool ? rawActivo : false;

    return Barrio(
      id: idLimpio,
      nombreOficial: rawNombre.trim(),
      parroquia: parroquia,
      nombresAlternativos: List<String>.unmodifiable(nombresAlternativos),
      estadoConfirmacion: estadoConfirmacion,
      fuente: fuente,
      actualizadoEl: actualizadoEl,
      activo: activo,
    );
  }
}
