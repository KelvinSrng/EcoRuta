import 'package:cloud_firestore/cloud_firestore.dart';

import '../../barrios/domain/barrio.dart';
import '../../horarios/domain/hora_minuto.dart';
import '../domain/estado_recorrido_oficial.dart';

abstract final class RecorridoFirestoreMapper {
  static EstadoRecorridoOficial? desdeMapa({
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

    final EstadoOperativoRecorrido? estadoOperativo =
        _parsearEstadoOperativo(datos['estadoOperativo']);

    final String? fuente = _textoOpcional(datos['fuente']);
    final DateTime? actualizadoEl = _parsearFechaUtc(datos['actualizadoEl']);
    final DateTime? validoHasta = _parsearFechaUtc(datos['validoHasta']);
    final String? tramoActual = _textoOpcional(datos['tramoActual']);
    final String? nombreFunda = _textoOpcional(datos['nombreFunda']);
    final String? claveColorFunda =
        _textoOpcional(datos['claveColorFunda'])?.toLowerCase();

    final EstimacionPasoCamion? estimacionPaso = _mapearEstimacion(datos);

    return EstadoRecorridoOficial(
      barrioId: barrioId,
      estadoOperativo: estadoOperativo,
      estadoConfirmacion: estadoConfirmacion,
      fuente: fuente,
      actualizadoEl: actualizadoEl,
      validoHasta: validoHasta,
      activo: activo,
      tramoActual: tramoActual,
      nombreFunda: nombreFunda,
      claveColorFunda: claveColorFunda,
      estimacionPaso: estimacionPaso,
    );
  }

  static EstadoOperativoRecorrido? _parsearEstadoOperativo(Object? raw) {
    if (raw is! String) {
      return null;
    }
    return switch (raw.trim()) {
      'proximo_a_iniciar' => EstadoOperativoRecorrido.proximoAIniciar,
      'en_recorrido' => EstadoOperativoRecorrido.enRecorrido,
      'completado' => EstadoOperativoRecorrido.completado,
      'con_novedad' => EstadoOperativoRecorrido.conNovedad,
      'sin_seguimiento_en_vivo' =>
        EstadoOperativoRecorrido.sinSeguimientoEnVivo,
      _ => null,
    };
  }

  static EstimacionPasoCamion? _mapearEstimacion(Map<String, dynamic> datos) {
    final Object? rawInicio = datos['horaEstimadaInicio'];
    final Object? rawFin = datos['horaEstimadaFin'];
    final HoraMinuto? inicio =
        HoraMinuto.parsear(rawInicio is String ? rawInicio : null);
    if (inicio == null) {
      return null;
    }

    final HoraMinuto? fin =
        HoraMinuto.parsear(rawFin is String ? rawFin : null);
    if (rawFin is String && rawFin.trim().isNotEmpty && fin == null) {
      return null;
    }
    if (fin != null && fin.enMinutos < inicio.enMinutos) {
      return null;
    }

    return EstimacionPasoCamion(
      horaEstimadaInicio: inicio,
      horaEstimadaFin: fin,
      notaReferencial: _textoOpcional(datos['notaEstimacion']),
    );
  }

  static String? _textoOpcional(Object? raw) {
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
    return null;
  }

  static DateTime? _parsearFechaUtc(Object? rawFecha) {
    if (rawFecha is Timestamp) {
      return rawFecha.toDate().toUtc();
    }
    if (rawFecha is DateTime) {
      return rawFecha.toUtc();
    }
    if (rawFecha is String) {
      return DateTime.tryParse(rawFecha)?.toUtc();
    }
    return null;
  }
}
