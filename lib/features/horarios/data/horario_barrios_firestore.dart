import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import '../../../core/reloj/reloj.dart';
import '../../barrios/domain/estado_consulta_barrio.dart';
import '../../barrios/domain/origen_dato.dart';
import '../domain/estado_horario_barrio.dart';
import '../domain/fiabilidad_horario.dart';
import '../domain/horario_barrio.dart';
import '../domain/horario_barrios_repository.dart';
import '../domain/horario_consultado.dart';
import '../domain/proxima_recoleccion.dart';
import 'horario_firestore_mapper.dart';

typedef ResultadoCrudoHorario = ({
  bool exists,
  Map<String, dynamic>? data,
  bool isFromCache,
});

typedef LectorHorarioFirestore = Future<ResultadoCrudoHorario> Function(
  String barrioId,
  GetOptions options,
);

class HorarioBarriosFirestore implements HorarioBarriosRepository {
  HorarioBarriosFirestore({
    required FirebaseFirestore firestore,
    required Reloj reloj,
    Duration timeout = const Duration(seconds: 10),
    LectorHorarioFirestore? lector,
  })  : _firestore = firestore,
        _reloj = reloj,
        _timeout = timeout,
        _lector = lector;

  final FirebaseFirestore _firestore;
  final Reloj _reloj;
  final Duration _timeout;
  final LectorHorarioFirestore? _lector;

  Future<ResultadoCrudoHorario> _leerDocumento(
    String barrioId,
    GetOptions options,
  ) async {
    final LectorHorarioFirestore? lectorPersonalizado = _lector;
    if (lectorPersonalizado != null) {
      return lectorPersonalizado(barrioId, options);
    }

    final DocumentSnapshot<Map<String, dynamic>> doc = await _firestore
        .collection('horarios_barrio')
        .doc(barrioId)
        .get(options);

    return (
      exists: doc.exists,
      data: doc.data(),
      isFromCache: doc.metadata.isFromCache,
    );
  }

  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async {
    final String idLimpio = barrioId.trim();
    if (idLimpio.isEmpty) {
      return HorarioSinPublicar(barrioId: idLimpio);
    }

    try {
      final ResultadoCrudoHorario resultado = await _leerDocumento(
        idLimpio,
        const GetOptions(source: Source.server),
      ).timeout(_timeout);

      final OrigenDato origen =
          resultado.isFromCache ? OrigenDato.cache : OrigenDato.servidor;
      return _construirDesdeResultado(idLimpio, resultado, origen) ??
          HorarioSinPublicar(barrioId: idLimpio);
    } on TimeoutException catch (error) {
      if (kDebugMode) {
        developer.log(
          'Tiempo agotado al consultar horario de barrio; intentando caché.',
          name: 'ecoruta.horarios',
          error: error,
        );
      }
      return _intentarCache(
        barrioId: idLimpio,
        tipoErrorSiFalla: TipoError.tiempoAgotado,
      );
    } on FirebaseException catch (error) {
      if (kDebugMode) {
        developer.log(
          'Error de Firestore (${error.code}) en horarios; intentando caché.',
          name: 'ecoruta.horarios',
        );
      }
      if (error.code == 'unavailable') {
        return _intentarCache(barrioId: idLimpio, sinConexion: true);
      }
      return _intentarCache(
        barrioId: idLimpio,
        tipoErrorSiFalla: TipoError.servicio,
      );
    } on Object catch (error) {
      if (kDebugMode) {
        developer.log(
          'Error inesperado al consultar horarios; intentando caché.',
          name: 'ecoruta.horarios',
          error: error,
        );
      }
      return _intentarCache(
        barrioId: idLimpio,
        tipoErrorSiFalla: TipoError.servicio,
      );
    }
  }

  Future<EstadoHorarioBarrio> _intentarCache({
    required String barrioId,
    bool sinConexion = false,
    TipoError tipoErrorSiFalla = TipoError.servicio,
  }) async {
    try {
      final ResultadoCrudoHorario cacheResultado = await _leerDocumento(
        barrioId,
        const GetOptions(source: Source.cache),
      );
      final EstadoHorarioBarrio? estado = _construirDesdeResultado(
        barrioId,
        cacheResultado,
        OrigenDato.cache,
      );
      if (estado != null) {
        return estado;
      }
    } on Object catch (_) {
      // Si la caché falla o no existe, se devuelve el estado de error original.
    }

    if (sinConexion) {
      return HorarioSinConexionSinDatos(barrioId: barrioId);
    }
    return HorarioError(barrioId: barrioId, tipo: tipoErrorSiFalla);
  }

  EstadoHorarioBarrio? _construirDesdeResultado(
    String barrioId,
    ResultadoCrudoHorario resultado,
    OrigenDato origen,
  ) {
    final Map<String, dynamic>? data = resultado.data;
    if (!resultado.exists || data == null) {
      return null;
    }

    final HorarioBarrio? horario = HorarioFirestoreMapper.desdeMapa(
      id: barrioId,
      datos: data,
    );
    if (horario == null || !horario.activo || horario.turnos.isEmpty) {
      return null;
    }

    final DateTime ahora = _reloj.ahora();
    return HorarioDisponible(
      horario: HorarioConsultado(
        horario: horario,
        origen: origen,
        fiabilidad: evaluarFiabilidadHorario(horario, ahora),
        turnosOrdenados: construirTurnosConEstado(horario.turnos, ahora),
        proxima: calcularProximaRecoleccion(horario.turnos, ahora),
      ),
    );
  }
}
