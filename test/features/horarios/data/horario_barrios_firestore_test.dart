import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/horarios/data/horario_barrios_firestore.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/horarios_fixture.dart';

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

void main() {
  group('HorarioBarriosFirestore con FakeFirebaseFirestore', () {
    test(
        'lee documento puntual del barrio y devuelve HorarioSinPublicar si falta o está inactivo',
        () async {
      final FakeFirebaseFirestore fake = FakeFirebaseFirestore();
      final HorarioBarriosFirestore repo = HorarioBarriosFirestore(
        firestore: fake,
        reloj: _RelojFijo(HorariosFixture.fechaReferenciaUtc),
      );

      final EstadoHorarioBarrio sinDoc =
          await repo.consultarPorBarrio('la-pradera');
      expect(sinDoc, isA<HorarioSinPublicar>());

      await fake
          .collection('horarios_barrio')
          .doc('san-sebastian')
          .set(<String, dynamic>{
        'barrioId': 'san-sebastian',
        'turnos': <Map<String, Object?>>[
          <String, Object?>{
            'diaSemana': 1,
            'horaInicio': '07:00',
            'horaFin': '09:00',
            'nombreFunda': 'Funda verde (orgánicos)',
            'claveColorFunda': 'verde',
          },
        ],
        'estadoConfirmacion': 'confirmado',
        'fuente': HorariosFixture.fuenteEjemplo,
        'actualizadoEl': Timestamp.fromDate(DateTime.utc(2026, 11, 15, 12)),
        'activo': true,
      });
      await fake
          .collection('horarios_barrio')
          .doc('inactivo')
          .set(<String, dynamic>{
        'barrioId': 'inactivo',
        'turnos': <Map<String, Object?>>[
          <String, Object?>{'diaSemana': 1, 'nombreFunda': 'Funda verde'},
        ],
        'activo': false,
      });

      final EstadoHorarioBarrio ok =
          await repo.consultarPorBarrio('san-sebastian');
      expect(ok, isA<HorarioDisponible>());
      expect((ok as HorarioDisponible).horario.origen, OrigenDato.servidor);

      final EstadoHorarioBarrio inactivo =
          await repo.consultarPorBarrio('inactivo');
      expect(inactivo, isA<HorarioSinPublicar>());
    });
  });

  group('HorarioBarriosFirestore resiliencia y caché', () {
    final ResultadoCrudoHorario cacheConDatos = (
      exists: true,
      data: <String, dynamic>{
        'barrioId': 'san-sebastian',
        'turnos': <Map<String, Object?>>[
          <String, Object?>{
            'diaSemana': 5,
            'horaInicio': '07:00',
            'horaFin': '09:00',
            'nombreFunda': 'Funda negra',
            'claveColorFunda': 'negra',
          },
        ],
        'estadoConfirmacion': 'confirmado',
        'fuente': HorariosFixture.fuenteEjemplo,
        'actualizadoEl': Timestamp.fromDate(DateTime.utc(2026, 11, 15, 12)),
        'activo': true,
      },
      isFromCache: true,
    );

    const ResultadoCrudoHorario cacheVacio = (
      exists: false,
      data: null,
      isFromCache: true,
    );

    test(
        'no cae a caché cuando el servidor confirma que el documento no existe',
        () async {
      bool cacheConsultado = false;
      final HorarioBarriosFirestore repo = HorarioBarriosFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(HorariosFixture.fechaReferenciaUtc),
        lector: (String barrioId, GetOptions options) async {
          if (options.source == Source.cache) {
            cacheConsultado = true;
            return cacheConDatos;
          }
          return (exists: false, data: null, isFromCache: false);
        },
      );

      final EstadoHorarioBarrio res =
          await repo.consultarPorBarrio('san-sebastian');
      expect(res, isA<HorarioSinPublicar>());
      expect(cacheConsultado, isFalse);
    });

    test('usa caché cuando servidor lanza unavailable y hay copia guardada',
        () async {
      final HorarioBarriosFirestore repo = HorarioBarriosFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(HorariosFixture.fechaReferenciaUtc),
        lector: (String barrioId, GetOptions options) async {
          if (options.source == Source.server) {
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'unavailable',
            );
          }
          return cacheConDatos;
        },
      );

      final EstadoHorarioBarrio res =
          await repo.consultarPorBarrio('san-sebastian');
      expect(res, isA<HorarioDisponible>());
      expect((res as HorarioDisponible).horario.origen, OrigenDato.cache);
    });

    test('devuelve HorarioSinConexionSinDatos cuando unavailable y caché vacía',
        () async {
      final HorarioBarriosFirestore repo = HorarioBarriosFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(HorariosFixture.fechaReferenciaUtc),
        lector: (String barrioId, GetOptions options) async {
          if (options.source == Source.server) {
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'unavailable',
            );
          }
          return cacheVacio;
        },
      );

      final EstadoHorarioBarrio res =
          await repo.consultarPorBarrio('san-sebastian');
      expect(res, isA<HorarioSinConexionSinDatos>());
    });

    test(
        'respalda en caché tras timeout de 10 s y da HorarioError(tiempoAgotado) sin caché',
        () async {
      bool conCache = false;
      final HorarioBarriosFirestore repo = HorarioBarriosFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(HorariosFixture.fechaReferenciaUtc),
        timeout: const Duration(milliseconds: 20),
        lector: (String barrioId, GetOptions options) async {
          if (options.source == Source.server) {
            return Completer<ResultadoCrudoHorario>().future;
          }
          return conCache ? cacheConDatos : cacheVacio;
        },
      );

      final EstadoHorarioBarrio sinCache =
          await repo.consultarPorBarrio('san-sebastian');
      expect(sinCache, isA<HorarioError>());
      expect((sinCache as HorarioError).tipo, TipoError.tiempoAgotado);

      conCache = true;
      final EstadoHorarioBarrio cacheado =
          await repo.consultarPorBarrio('san-sebastian');
      expect(cacheado, isA<HorarioDisponible>());
      expect((cacheado as HorarioDisponible).horario.origen, OrigenDato.cache);
    });

    test('devuelve HorarioError(servicio) ante error interno sin caché',
        () async {
      final HorarioBarriosFirestore repo = HorarioBarriosFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(HorariosFixture.fechaReferenciaUtc),
        lector: (String barrioId, GetOptions options) async {
          if (options.source == Source.server) {
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'internal',
            );
          }
          return cacheVacio;
        },
      );

      final EstadoHorarioBarrio res =
          await repo.consultarPorBarrio('san-sebastian');
      expect(res, isA<HorarioError>());
      expect((res as HorarioError).tipo, TipoError.servicio);
    });
  });
}
