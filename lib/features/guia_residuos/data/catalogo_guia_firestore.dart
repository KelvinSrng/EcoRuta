import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import '../../../core/reloj/reloj.dart';
import '../../barrios/domain/estado_consulta_barrio.dart';
import '../../barrios/domain/fiabilidad.dart';
import '../../barrios/domain/origen_dato.dart';
import '../domain/estado_guia_residuos.dart';
import '../domain/fiabilidad_guia.dart';
import '../domain/guia_consultada.dart';
import '../domain/guia_funda.dart';
import '../domain/guia_residuos_repository.dart';
import '../domain/residuo_clasificado.dart';
import 'guia_firestore_mapper.dart';

typedef ResultadoCrudoGuia = ({
  List<({String id, Map<String, dynamic> data})> categorias,
  List<({String id, Map<String, dynamic> data})> residuos,
  bool isFromCache,
});

typedef LectorGuiaFirestore = Future<ResultadoCrudoGuia> Function(
  GetOptions options,
);

class CatalogoGuiaFirestore implements GuiaResiduosRepository {
  CatalogoGuiaFirestore({
    required FirebaseFirestore firestore,
    required Reloj reloj,
    Duration timeout = const Duration(seconds: 10),
    LectorGuiaFirestore? lector,
  })  : _firestore = firestore,
        _reloj = reloj,
        _timeout = timeout,
        _lector = lector;

  final FirebaseFirestore _firestore;
  final Reloj _reloj;
  final Duration _timeout;
  final LectorGuiaFirestore? _lector;

  Future<ResultadoCrudoGuia> _leerDesdeFirestore(GetOptions options) async {
    final LectorGuiaFirestore? lectorPersonalizado = _lector;
    if (lectorPersonalizado != null) {
      return lectorPersonalizado(options);
    }

    final Future<QuerySnapshot<Map<String, dynamic>>> consultaFundas =
        _firestore
            .collection('guia_fundas')
            .where('activo', isEqualTo: true)
            .get(options);
    final Future<QuerySnapshot<Map<String, dynamic>>> consultaResiduos =
        _firestore
            .collection('residuos_clasificados')
            .where('activo', isEqualTo: true)
            .get(options);

    final List<QuerySnapshot<Map<String, dynamic>>> snapshots =
        await Future.wait<QuerySnapshot<Map<String, dynamic>>>(
      <Future<QuerySnapshot<Map<String, dynamic>>>>[
        consultaFundas,
        consultaResiduos,
      ],
    );

    final QuerySnapshot<Map<String, dynamic>> snapFundas = snapshots[0];
    final QuerySnapshot<Map<String, dynamic>> snapResiduos = snapshots[1];

    return (
      categorias: snapFundas.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) => (
              id: doc.id,
              data: doc.data(),
            ),
          )
          .toList(growable: false),
      residuos: snapResiduos.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) => (
              id: doc.id,
              data: doc.data(),
            ),
          )
          .toList(growable: false),
      isFromCache:
          snapFundas.metadata.isFromCache || snapResiduos.metadata.isFromCache,
    );
  }

  @override
  Future<EstadoGuiaResiduos> consultarGuia() async {
    try {
      final ResultadoCrudoGuia resultado =
          await _leerDesdeFirestore(const GetOptions(source: Source.server))
              .timeout(_timeout);
      final OrigenDato origen =
          resultado.isFromCache ? OrigenDato.cache : OrigenDato.servidor;
      return _construirResultado(resultado, origen);
    } on TimeoutException catch (error) {
      if (kDebugMode) {
        developer.log(
          'Tiempo agotado al consultar guía de residuos; intentando caché.',
          name: 'ecoruta.guia_residuos',
          error: error,
        );
      }
      return _intentarCache(tipoErrorSiFalla: TipoError.tiempoAgotado);
    } on FirebaseException catch (error) {
      if (kDebugMode) {
        developer.log(
          'Error de Firestore (${error.code}) en guía; intentando caché.',
          name: 'ecoruta.guia_residuos',
        );
      }
      if (error.code == 'unavailable') {
        return _intentarCache(sinConexion: true);
      }
      return _intentarCache(tipoErrorSiFalla: TipoError.servicio);
    } on Object catch (error) {
      if (kDebugMode) {
        developer.log(
          'Error inesperado al consultar guía; intentando caché.',
          name: 'ecoruta.guia_residuos',
          error: error,
        );
      }
      return _intentarCache(tipoErrorSiFalla: TipoError.servicio);
    }
  }

  Future<EstadoGuiaResiduos> _intentarCache({
    bool sinConexion = false,
    TipoError tipoErrorSiFalla = TipoError.servicio,
  }) async {
    try {
      final ResultadoCrudoGuia cacheResultado =
          await _leerDesdeFirestore(const GetOptions(source: Source.cache));
      final EstadoGuiaResiduos estado =
          _construirResultado(cacheResultado, OrigenDato.cache);
      if (estado is GuiaDisponible) {
        return estado;
      }
    } on Object catch (_) {
      // Si la caché falla o no existe, se devuelve el estado de error original.
    }

    if (sinConexion) {
      return const GuiaSinConexionSinDatos();
    }
    return GuiaError(tipo: tipoErrorSiFalla);
  }

  EstadoGuiaResiduos _construirResultado(
    ResultadoCrudoGuia crudo,
    OrigenDato origen,
  ) {
    final DateTime ahora = _reloj.ahora();

    final List<GuiaFunda> categoriasValidas = <GuiaFunda>[];
    for (final ({String id, Map<String, dynamic> data}) doc
        in crudo.categorias) {
      final GuiaFunda? cat = GuiaFirestoreMapper.categoriaDesdeMapa(
        id: doc.id,
        datos: doc.data,
      );
      if (cat != null && cat.activo) {
        categoriasValidas.add(cat);
      }
    }
    categoriasValidas.sort((GuiaFunda a, GuiaFunda b) {
      final int cmpOrden = a.orden.compareTo(b.orden);
      if (cmpOrden != 0) {
        return cmpOrden;
      }
      return a.nombreFunda.toLowerCase().compareTo(b.nombreFunda.toLowerCase());
    });

    final Map<String, GuiaFunda> categoriasPorId = <String, GuiaFunda>{
      for (final GuiaFunda cat in categoriasValidas) cat.id: cat,
    };

    final List<CategoriaGuiaConsultada> regulares = <CategoriaGuiaConsultada>[];
    final List<CategoriaGuiaConsultada> especialesCat =
        <CategoriaGuiaConsultada>[];

    for (final GuiaFunda cat in categoriasValidas) {
      final CategoriaGuiaConsultada consultada = CategoriaGuiaConsultada(
        categoria: cat,
        origen: origen,
        fiabilidad: evaluarFiabilidadCategoria(cat, ahora),
      );
      if (cat.esManejoEspecial) {
        especialesCat.add(consultada);
      } else {
        regulares.add(consultada);
      }
    }

    final List<ResiduoConsultado> residuosConsultados = <ResiduoConsultado>[];
    final List<ResiduoConsultado> residuosEspeciales = <ResiduoConsultado>[];

    for (final ({String id, Map<String, dynamic> data}) doc in crudo.residuos) {
      final ResiduoClasificado? residuo = GuiaFirestoreMapper.residuoDesdeMapa(
        id: doc.id,
        datos: doc.data,
      );
      if (residuo == null || !residuo.activo) {
        continue;
      }
      final GuiaFunda? vinculada = residuo.guiaFundaId != null
          ? categoriasPorId[residuo.guiaFundaId!]
          : null;
      final Fiabilidad fiabilidad = evaluarFiabilidadResiduo(
        residuo,
        ahora,
        categoriaVinculada: vinculada,
      );

      final bool mostrarFunda = fiabilidad != Fiabilidad.noConfirmado &&
          residuo.disposicion != DisposicionResiduo.sinClasificacionConfirmada;
      final String? nombreFundaEfectiva = !mostrarFunda
          ? null
          : ((vinculada?.nombreFunda.trim().isNotEmpty ?? false)
              ? vinculada!.nombreFunda.trim()
              : residuo.nombreFunda?.trim());
      final String? claveEfectiva = !mostrarFunda
          ? null
          : ((vinculada?.claveColorFunda?.trim().isNotEmpty ?? false)
              ? vinculada!.claveColorFunda!.trim()
              : residuo.claveColorFunda?.trim());

      final ResiduoConsultado consultado = ResiduoConsultado(
        residuo: residuo,
        origen: origen,
        fiabilidad: fiabilidad,
        nombreFundaEfectiva: nombreFundaEfectiva,
        claveColorFundaEfectiva: claveEfectiva,
      );
      residuosConsultados.add(consultado);
      if (residuo.disposicion == DisposicionResiduo.manejoEspecial) {
        residuosEspeciales.add(consultado);
      }
    }

    final CategoriaEspecialConsultada? seccionEspecial =
        construirSeccionEspecial(
      categoriasEspeciales: especialesCat,
      residuosEspeciales: residuosEspeciales,
      origen: origen,
    );

    if (regulares.isEmpty &&
        residuosConsultados.isEmpty &&
        seccionEspecial == null) {
      return GuiaCatalogoVacio(origen: origen);
    }

    final List<Fiabilidad> estados = <Fiabilidad>[
      for (final CategoriaGuiaConsultada c in regulares) c.fiabilidad,
      for (final ResiduoConsultado r in residuosConsultados) r.fiabilidad,
      if (seccionEspecial != null) seccionEspecial.fiabilidad,
    ];

    return GuiaDisponible(
      guia: GuiaConsultada(
        categorias: List<CategoriaGuiaConsultada>.unmodifiable(regulares),
        residuos: List<ResiduoConsultado>.unmodifiable(residuosConsultados),
        seccionEspecial: seccionEspecial,
        origen: origen,
        fiabilidadGeneral: combinarFiabilidadGuia(estados),
      ),
    );
  }
}
