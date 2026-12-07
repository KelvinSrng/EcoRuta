import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import '../../../core/reloj/reloj.dart';
import '../domain/barrio.dart';
import '../domain/barrio_consultado.dart';
import '../domain/catalogo_barrios_repository.dart';
import '../domain/estado_consulta_barrio.dart';
import '../domain/fiabilidad.dart';
import '../domain/origen_dato.dart';
import 'barrio_firestore_mapper.dart';

typedef ResultadoCrudoBarrios = ({
  List<({String id, Map<String, dynamic> data})> docs,
  bool isFromCache,
});

typedef LectorBarriosFirestore = Future<ResultadoCrudoBarrios> Function(
  GetOptions options,
);

class CatalogoBarriosFirestore implements CatalogoBarriosRepository {
  CatalogoBarriosFirestore({
    required FirebaseFirestore firestore,
    required Reloj reloj,
    Duration timeout = const Duration(seconds: 10),
    LectorBarriosFirestore? lector,
  })  : _firestore = firestore,
        _reloj = reloj,
        _timeout = timeout,
        _lector = lector;

  final FirebaseFirestore _firestore;
  final Reloj _reloj;
  final Duration _timeout;
  final LectorBarriosFirestore? _lector;

  Future<ResultadoCrudoBarrios> _leerDesdeFirestore(GetOptions options) async {
    final LectorBarriosFirestore? lectorPersonalizado = _lector;
    if (lectorPersonalizado != null) {
      return lectorPersonalizado(options);
    }

    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection('barrios')
        .where('activo', isEqualTo: true)
        .get(options);

    return (
      docs: snapshot.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) => (
              id: doc.id,
              data: doc.data(),
            ),
          )
          .toList(growable: false),
      isFromCache: snapshot.metadata.isFromCache,
    );
  }

  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() async {
    try {
      final ResultadoCrudoBarrios resultado =
          await _leerDesdeFirestore(const GetOptions(source: Source.server))
              .timeout(_timeout);
      final OrigenDato origen =
          resultado.isFromCache ? OrigenDato.cache : OrigenDato.servidor;
      return _construirResultado(resultado.docs, origen);
    } on TimeoutException catch (error) {
      if (kDebugMode) {
        developer.log(
          'Tiempo agotado al consultar barrios; intentando caché.',
          name: 'ecoruta.barrios',
          error: error,
        );
      }
      return _intentarCache(tipoErrorSiFalla: TipoError.tiempoAgotado);
    } on FirebaseException catch (error) {
      if (kDebugMode) {
        developer.log(
          'Error de Firestore (${error.code}); intentando caché.',
          name: 'ecoruta.barrios',
        );
      }
      if (error.code == 'unavailable') {
        return _intentarCache(sinConexion: true);
      }
      return _intentarCache(tipoErrorSiFalla: TipoError.servicio);
    } on Object catch (error) {
      if (kDebugMode) {
        developer.log(
          'Error inesperado al consultar barrios; intentando caché.',
          name: 'ecoruta.barrios',
          error: error,
        );
      }
      return _intentarCache(tipoErrorSiFalla: TipoError.servicio);
    }
  }

  Future<EstadoConsultaBarrio> _intentarCache({
    bool sinConexion = false,
    TipoError tipoErrorSiFalla = TipoError.servicio,
  }) async {
    try {
      final ResultadoCrudoBarrios cacheResultado =
          await _leerDesdeFirestore(const GetOptions(source: Source.cache));

      final EstadoConsultaBarrio resultado =
          _construirResultado(cacheResultado.docs, OrigenDato.cache);
      if (resultado is ConsultaDisponible) {
        return resultado;
      }
    } on Object catch (_) {
      // Si la caché falla o no existe, se devuelve el estado de error original.
    }

    if (sinConexion) {
      return const ConsultaSinConexionSinDatos();
    }
    return ConsultaError(tipo: tipoErrorSiFalla);
  }

  EstadoConsultaBarrio _construirResultado(
    List<({String id, Map<String, dynamic> data})> docs,
    OrigenDato origen,
  ) {
    final DateTime ahora = _reloj.ahora();
    final List<BarrioConsultado> barrios = <BarrioConsultado>[];

    for (final ({String id, Map<String, dynamic> data}) doc in docs) {
      final Barrio? barrio = BarrioFirestoreMapper.desdeMapa(
        id: doc.id,
        datos: doc.data,
      );
      if (barrio != null && barrio.activo) {
        barrios.add(
          BarrioConsultado(
            barrio: barrio,
            origen: origen,
            fiabilidad: evaluarFiabilidad(barrio, ahora),
          ),
        );
      }
    }

    if (barrios.isEmpty) {
      return ConsultaCatalogoVacio(origen: origen);
    }

    return ConsultaDisponible(
      barrios: List<BarrioConsultado>.unmodifiable(barrios),
      origen: origen,
    );
  }
}
