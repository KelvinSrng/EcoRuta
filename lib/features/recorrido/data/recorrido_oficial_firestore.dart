import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import '../../../core/reloj/reloj.dart';
import '../../barrios/domain/estado_consulta_barrio.dart';
import '../../barrios/domain/fiabilidad.dart';
import '../../barrios/domain/origen_dato.dart';
import '../domain/consulta_estado_recorrido.dart';
import '../domain/estado_recorrido_oficial.dart';
import '../domain/fiabilidad_recorrido.dart';
import '../domain/recorrido_oficial_repository.dart';
import 'recorrido_firestore_mapper.dart';

typedef ObtenerFirestoreRecorrido = FirebaseFirestore Function();

typedef ResultadoCrudoRecorrido = ({
  bool exists,
  Map<String, dynamic>? data,
  bool isFromCache,
});

typedef LectorRecorridoFirestore = Future<ResultadoCrudoRecorrido> Function(
  String barrioId,
  GetOptions options,
);

/// Repositorio de solo lectura para consultar `/estados_recorrido/{barrioId}`
/// en Cloud Firestore con respaldo automático en caché local offline.
class RecorridoOficialFirestore implements RecorridoOficialRepository {
  RecorridoOficialFirestore({
    ObtenerFirestoreRecorrido? obtenerFirestore,
    required Reloj reloj,
    Duration timeout = const Duration(seconds: 10),
    LectorRecorridoFirestore? lector,
  })  : _obtenerFirestore =
            obtenerFirestore ?? (() => FirebaseFirestore.instance),
        _reloj = reloj,
        _timeout = timeout,
        _lector = lector;

  final ObtenerFirestoreRecorrido _obtenerFirestore;
  final Reloj _reloj;
  final Duration _timeout;
  final LectorRecorridoFirestore? _lector;

  Future<ResultadoCrudoRecorrido> _leerDocumento(
    String barrioId,
    GetOptions options,
  ) async {
    final LectorRecorridoFirestore? lectorPersonalizado = _lector;
    if (lectorPersonalizado != null) {
      return lectorPersonalizado(barrioId, options);
    }

    final DocumentSnapshot<Map<String, dynamic>> doc = await _obtenerFirestore()
        .collection('estados_recorrido')
        .doc(barrioId)
        .get(options);

    return (
      exists: doc.exists,
      data: doc.data(),
      isFromCache: doc.metadata.isFromCache,
    );
  }

  @override
  Future<EstadoConsultaRecorrido> consultarPorBarrio({
    required String barrioId,
    required String nombreBarrio,
  }) async {
    final String idLimpio = barrioId.trim();
    if (idLimpio.isEmpty) {
      return RecorridoSinSeguimientoPublicado(
        barrioId: idLimpio,
        nombreBarrio: nombreBarrio,
      );
    }

    try {
      final ResultadoCrudoRecorrido resultado = await _leerDocumento(
        idLimpio,
        const GetOptions(source: Source.server),
      ).timeout(_timeout);

      final OrigenDato origen =
          resultado.isFromCache ? OrigenDato.cache : OrigenDato.servidor;
      return _construirDesdeResultado(
        barrioId: idLimpio,
        nombreBarrio: nombreBarrio,
        resultado: resultado,
        origen: origen,
      );
    } on TimeoutException catch (error) {
      if (kDebugMode) {
        developer.log(
          'Tiempo agotado al consultar estado del recorrido; intentando caché.',
          name: 'ecoruta.recorrido',
          error: error,
        );
      }
      return _intentarCache(
        barrioId: idLimpio,
        nombreBarrio: nombreBarrio,
        tipoErrorSiFalla: TipoError.tiempoAgotado,
      );
    } on FirebaseException catch (error) {
      if (kDebugMode) {
        developer.log(
          'Error de Firestore (${error.code}) en recorrido; intentando caché.',
          name: 'ecoruta.recorrido',
        );
      }
      if (error.code == 'unavailable') {
        return _intentarCache(
          barrioId: idLimpio,
          nombreBarrio: nombreBarrio,
          sinConexion: true,
        );
      }
      return _intentarCache(
        barrioId: idLimpio,
        nombreBarrio: nombreBarrio,
        tipoErrorSiFalla: TipoError.servicio,
      );
    } on Object catch (error) {
      if (kDebugMode) {
        developer.log(
          'Error inesperado al consultar estado del recorrido; intentando caché.',
          name: 'ecoruta.recorrido',
          error: error,
        );
      }
      return _intentarCache(
        barrioId: idLimpio,
        nombreBarrio: nombreBarrio,
        tipoErrorSiFalla: TipoError.servicio,
      );
    }
  }

  Future<EstadoConsultaRecorrido> _intentarCache({
    required String barrioId,
    required String nombreBarrio,
    bool sinConexion = false,
    TipoError tipoErrorSiFalla = TipoError.servicio,
  }) async {
    try {
      final ResultadoCrudoRecorrido cacheResultado = await _leerDocumento(
        barrioId,
        const GetOptions(source: Source.cache),
      );
      if (cacheResultado.exists && cacheResultado.data != null) {
        return _construirDesdeResultado(
          barrioId: barrioId,
          nombreBarrio: nombreBarrio,
          resultado: cacheResultado,
          origen: OrigenDato.cache,
        );
      }
    } on Object catch (_) {
      // Si la caché falla o está vacía, se devuelve la condición de red/error original.
    }

    if (sinConexion) {
      return RecorridoSinConexionSinDatos(barrioId: barrioId);
    }
    return RecorridoError(
      barrioId: barrioId,
      mensajeServicioAgotado: tipoErrorSiFalla == TipoError.tiempoAgotado,
    );
  }

  EstadoConsultaRecorrido _construirDesdeResultado({
    required String barrioId,
    required String nombreBarrio,
    required ResultadoCrudoRecorrido resultado,
    required OrigenDato origen,
  }) {
    final Map<String, dynamic>? data = resultado.data;
    if (!resultado.exists || data == null) {
      return RecorridoSinSeguimientoPublicado(
        barrioId: barrioId,
        nombreBarrio: nombreBarrio,
      );
    }

    final EstadoRecorridoOficial? registro = RecorridoFirestoreMapper.desdeMapa(
      id: barrioId,
      datos: data,
    );
    if (registro == null || !registro.activo) {
      return RecorridoSinSeguimientoPublicado(
        barrioId: barrioId,
        nombreBarrio: nombreBarrio,
      );
    }

    final Fiabilidad fiabilidad =
        evaluarFiabilidadRecorrido(registro, _reloj.ahora());

    if (registro.estadoOperativo ==
        EstadoOperativoRecorrido.sinSeguimientoEnVivo) {
      return RecorridoSinSeguimientoPublicado(
        barrioId: barrioId,
        nombreBarrio: nombreBarrio,
        origenPublicacion: origen,
        fiabilidadPublicacion: fiabilidad,
        fuentePublicacion: registro.fuente,
        actualizadoElPublicacion: registro.actualizadoEl,
      );
    }

    return RecorridoPublicadoDisponible(
      publicacion: PublicacionRecorridoVerificada(
        datos: registro,
        origen: origen,
        fiabilidad: fiabilidad,
      ),
      nombreBarrio: nombreBarrio,
    );
  }
}
