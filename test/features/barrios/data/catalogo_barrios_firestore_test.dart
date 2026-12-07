import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/features/barrios/data/catalogo_barrios_firestore.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/barrios_fixture.dart';

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

void main() {
  group('CatalogoBarriosFirestore con FakeFirebaseFirestore', () {
    test('filtra activos y devuelve ConsultaCatalogoVacio cuando está vacío',
        () async {
      final FakeFirebaseFirestore fake = FakeFirebaseFirestore();
      final CatalogoBarriosFirestore repo = CatalogoBarriosFirestore(
        firestore: fake,
        reloj: _RelojFijo(BarriosFixture.fechaReferencia),
      );

      final EstadoConsultaBarrio vacio = await repo.consultarCatalogo();
      expect(vacio, isA<ConsultaCatalogoVacio>());

      await fake
          .collection('barrios')
          .doc('san-sebastian')
          .set(<String, dynamic>{
        'nombreOficial': 'San Sebastián',
        'parroquia': 'San Sebastián',
        'estadoConfirmacion': 'confirmado',
        'fuente': BarriosFixture.fuenteEjemplo,
        'actualizadoEl': Timestamp.fromDate(DateTime.utc(2026, 11, 15, 12)),
        'activo': true,
      });
      await fake.collection('barrios').doc('retirado').set(<String, dynamic>{
        'nombreOficial': 'Retirado',
        'estadoConfirmacion': 'confirmado',
        'fuente': BarriosFixture.fuenteEjemplo,
        'actualizadoEl': Timestamp.fromDate(DateTime.utc(2026, 11, 15, 12)),
        'activo': false,
      });

      final EstadoConsultaBarrio disponible = await repo.consultarCatalogo();
      expect(disponible, isA<ConsultaDisponible>());
      final ConsultaDisponible ok = disponible as ConsultaDisponible;
      expect(ok.origen, OrigenDato.servidor);
      expect(ok.barrios, hasLength(1));
      expect(ok.barrios.first.barrio.id, 'san-sebastian');
    });
  });

  group('CatalogoBarriosFirestore resiliencia y caché', () {
    final ResultadoCrudoBarrios snapshotCacheConDatos = (
      docs: <({String id, Map<String, dynamic> data})>[
        (
          id: 'san-sebastian',
          data: <String, dynamic>{
            'nombreOficial': 'San Sebastián',
            'estadoConfirmacion': 'confirmado',
            'fuente': BarriosFixture.fuenteEjemplo,
            'actualizadoEl': Timestamp.fromDate(DateTime.utc(2026, 11, 15, 12)),
            'activo': true,
          },
        ),
      ],
      isFromCache: true,
    );

    const ResultadoCrudoBarrios snapshotCacheVacio = (
      docs: <({String id, Map<String, dynamic> data})>[],
      isFromCache: true,
    );

    test('usa caché cuando servidor lanza unavailable y hay copia guardada',
        () async {
      final CatalogoBarriosFirestore repo = CatalogoBarriosFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(BarriosFixture.fechaReferencia),
        lector: (GetOptions options) async {
          if (options.source == Source.server) {
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'unavailable',
            );
          }
          return snapshotCacheConDatos;
        },
      );

      final EstadoConsultaBarrio res = await repo.consultarCatalogo();
      expect(res, isA<ConsultaDisponible>());
      expect((res as ConsultaDisponible).origen, OrigenDato.cache);
    });

    test(
        'devuelve ConsultaSinConexionSinDatos cuando unavailable y caché vacía',
        () async {
      final CatalogoBarriosFirestore repo = CatalogoBarriosFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(BarriosFixture.fechaReferencia),
        lector: (GetOptions options) async {
          if (options.source == Source.server) {
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'unavailable',
            );
          }
          return snapshotCacheVacio;
        },
      );

      final EstadoConsultaBarrio res = await repo.consultarCatalogo();
      expect(res, isA<ConsultaSinConexionSinDatos>());
    });

    test(
        'respalda en caché tras timeout de 10 s y da Error tiempoAgotado sin caché',
        () async {
      bool cacheConDatos = false;
      final CatalogoBarriosFirestore repo = CatalogoBarriosFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(BarriosFixture.fechaReferencia),
        timeout: const Duration(milliseconds: 20),
        lector: (GetOptions options) async {
          if (options.source == Source.server) {
            return Completer<ResultadoCrudoBarrios>().future;
          }
          return cacheConDatos ? snapshotCacheConDatos : snapshotCacheVacio;
        },
      );

      final EstadoConsultaBarrio sinCache = await repo.consultarCatalogo();
      expect(sinCache, isA<ConsultaError>());
      expect((sinCache as ConsultaError).tipo, TipoError.tiempoAgotado);

      cacheConDatos = true;
      final EstadoConsultaBarrio conCache = await repo.consultarCatalogo();
      expect(conCache, isA<ConsultaDisponible>());
      expect((conCache as ConsultaDisponible).origen, OrigenDato.cache);
    });

    test(
        'devuelve Error(servicio) ante error distinto de unavailable sin caché',
        () async {
      final CatalogoBarriosFirestore repo = CatalogoBarriosFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(BarriosFixture.fechaReferencia),
        lector: (GetOptions options) async {
          if (options.source == Source.server) {
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'internal',
            );
          }
          return snapshotCacheVacio;
        },
      );

      final EstadoConsultaBarrio res = await repo.consultarCatalogo();
      expect(res, isA<ConsultaError>());
      expect((res as ConsultaError).tipo, TipoError.servicio);
    });
  });
}
