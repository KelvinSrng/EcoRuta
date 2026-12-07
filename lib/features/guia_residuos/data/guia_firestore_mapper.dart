import 'package:cloud_firestore/cloud_firestore.dart';

import '../../barrios/domain/barrio.dart';
import '../domain/guia_funda.dart';
import '../domain/residuo_clasificado.dart';

abstract final class GuiaFirestoreMapper {
  static GuiaFunda? categoriaDesdeMapa({
    required String id,
    required Map<String, dynamic> datos,
  }) {
    final String idLimpio = id.trim();
    if (idLimpio.isEmpty) {
      return null;
    }

    final String? nombreFunda = _textoOpcional(datos['nombreFunda']);
    if (nombreFunda == null) {
      return null;
    }

    final Object? rawEspecial = datos['esManejoEspecial'];
    final bool esManejoEspecial = rawEspecial is bool ? rawEspecial : false;

    final Object? rawActivo = datos['activo'];
    final bool activo = rawActivo is bool ? rawActivo : false;

    return GuiaFunda(
      id: idLimpio,
      nombreFunda: nombreFunda,
      claveColorFunda: _textoOpcional(datos['claveColorFunda']),
      esManejoEspecial: esManejoEspecial,
      orden: _parsearOrden(datos['orden']),
      resumen: _textoOpcional(datos['resumen']),
      residuosIncluidos: _listaTextos(datos['residuosIncluidos']),
      residuosExcluidos: _listaTextos(datos['residuosExcluidos']),
      indicaciones: _textoOpcional(datos['indicaciones']),
      estadoConfirmacion: _parsearConfirmacion(datos['estadoConfirmacion']),
      fuente: _textoOpcional(datos['fuente']),
      actualizadoEl: _parsearFechaUtc(datos['actualizadoEl']),
      activo: activo,
    );
  }

  static ResiduoClasificado? residuoDesdeMapa({
    required String id,
    required Map<String, dynamic> datos,
  }) {
    final String idLimpio = id.trim();
    if (idLimpio.isEmpty) {
      return null;
    }

    final String? nombre = _textoOpcional(datos['nombre']);
    if (nombre == null) {
      return null;
    }

    final Object? rawActivo = datos['activo'];
    final bool activo = rawActivo is bool ? rawActivo : false;

    return ResiduoClasificado(
      id: idLimpio,
      nombre: nombre,
      palabrasClave: _listaTextos(datos['palabrasClave']),
      disposicion: _parsearDisposicion(datos['disposicion']),
      guiaFundaId: _textoOpcional(datos['guiaFundaId']),
      nombreFunda: _textoOpcional(datos['nombreFunda']),
      claveColorFunda: _textoOpcional(datos['claveColorFunda']),
      nota: _textoOpcional(datos['nota']),
      estadoConfirmacion: _parsearConfirmacion(datos['estadoConfirmacion']),
      fuente: _textoOpcional(datos['fuente']),
      actualizadoEl: _parsearFechaUtc(datos['actualizadoEl']),
      activo: activo,
    );
  }

  static String? _textoOpcional(Object? raw) {
    if (raw is! String) {
      return null;
    }
    final String limpio = raw.trim();
    return limpio.isEmpty ? null : limpio;
  }

  static List<String> _listaTextos(Object? raw) {
    if (raw is! Iterable<Object?>) {
      return const <String>[];
    }
    final List<String> resultado = <String>[];
    for (final Object? item in raw) {
      if (item is String) {
        final String limpio = item.trim();
        if (limpio.isNotEmpty) {
          resultado.add(limpio);
        }
      }
    }
    return List<String>.unmodifiable(resultado);
  }

  static int _parsearOrden(Object? raw) {
    if (raw is int) {
      return raw;
    }
    if (raw is num) {
      return raw.toInt();
    }
    return 999;
  }

  static EstadoConfirmacion _parsearConfirmacion(Object? raw) {
    return raw == 'confirmado'
        ? EstadoConfirmacion.confirmado
        : EstadoConfirmacion.noConfirmado;
  }

  static DisposicionResiduo _parsearDisposicion(Object? raw) {
    return switch (raw) {
      'en_funda' => DisposicionResiduo.enFunda,
      'manejo_especial' => DisposicionResiduo.manejoEspecial,
      _ => DisposicionResiduo.sinClasificacionConfirmada,
    };
  }

  static DateTime? _parsearFechaUtc(Object? raw) {
    if (raw is Timestamp) {
      return raw.toDate().toUtc();
    }
    if (raw is DateTime) {
      return raw.toUtc();
    }
    if (raw is String) {
      return DateTime.tryParse(raw)?.toUtc();
    }
    return null;
  }
}
