import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/features/barrios/domain/fiabilidad.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/recorrido/data/recorrido_oficial_firestore.dart';
import 'package:ecoruta_loja/features/recorrido/domain/consulta_estado_recorrido.dart';
import 'package:ecoruta_loja/features/recorrido/domain/estado_recorrido_oficial.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/recorrido_fixture.dart';

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

void main() {
  final DateTime ahora = RecorridoFixture.fechaReferenciaUtc;

  test('lee estado vigente desde FakeFirebaseFirestore por barrioId', () async {
    final FakeFirebaseFirestore fakeDb = FakeFirebaseFirestore();
    await fakeDb
        .collection('estados_recorrido')
        .doc('san-sebastian')
        .set(<String, dynamic>{
      'barrioId': 'san-sebastian',
      'estadoOperativo': 'en_recorrido',
      'estadoConfirmacion': 'confirmado',
      'fuente': RecorridoFixture.fuenteEjemplo,
      'actualizadoEl':
          Timestamp.fromDate(ahora.subtract(const Duration(minutes: 20))),
      'tramoActual': 'Av. Universitaria y 10 de Agosto',
      'nombreFunda': 'Funda verde (orgánicos)',
      'claveColorFunda': 'verde',
      'horaEstimadaInicio': '14:40',
      'horaEstimadaFin': '15:10',
      'activo': true,
    });

    final RecorridoOficialFirestore repo = RecorridoOficialFirestore(
      obtenerFirestore: () => fakeDb,
      reloj: _RelojFijo(ahora),
    );

    final EstadoConsultaRecorrido resultado = await repo.consultarPorBarrio(
      barrioId: 'san-sebastian',
      nombreBarrio: 'San Sebastián',
    );

    expect(resultado, isA<RecorridoPublicadoDisponible>());
    final RecorridoPublicadoDisponible disponible =
        resultado as RecorridoPublicadoDisponible;
    expect(disponible.publicacion.origen, OrigenDato.servidor);
    expect(disponible.publicacion.fiabilidad, Fiabilidad.vigente);
    expect(
      disponible.publicacion.datos.estadoOperativo,
      EstadoOperativoRecorrido.enRecorrido,
    );
    expect(disponible.publicacion.datos.tramoActual,
        'Av. Universitaria y 10 de Agosto');
  });

  test(
      'retorna RecorridoSinSeguimientoPublicado cuando no existe documento o !activo',
      () async {
    final FakeFirebaseFirestore fakeDb = FakeFirebaseFirestore();
    await fakeDb
        .collection('estados_recorrido')
        .doc('inactivo')
        .set(<String, dynamic>{
      'barrioId': 'inactivo',
      'estadoOperativo': 'en_recorrido',
      'estadoConfirmacion': 'confirmado',
      'fuente': RecorridoFixture.fuenteEjemplo,
      'actualizadoEl': Timestamp.fromDate(ahora),
      'activo': false,
    });

    final RecorridoOficialFirestore repo = RecorridoOficialFirestore(
      obtenerFirestore: () => fakeDb,
      reloj: _RelojFijo(ahora),
    );

    final EstadoConsultaRecorrido sinDoc = await repo.consultarPorBarrio(
      barrioId: 'la-pradera',
      nombreBarrio: 'La Pradera',
    );
    expect(sinDoc, isA<RecorridoSinSeguimientoPublicado>());

    final EstadoConsultaRecorrido inactivo = await repo.consultarPorBarrio(
      barrioId: 'inactivo',
      nombreBarrio: 'Inactivo',
    );
    expect(inactivo, isA<RecorridoSinSeguimientoPublicado>());
  });

  test(
      'sinSeguimientoEnVivo conserva origen, fiabilidad y metadatos sin afirmar seguimiento activo',
      () async {
    final DateTime actualizado = ahora.subtract(const Duration(hours: 3));
    final RecorridoOficialFirestore repo = RecorridoOficialFirestore(
      obtenerFirestore: () => FakeFirebaseFirestore(),
      reloj: _RelojFijo(ahora),
      lector: (String barrioId, GetOptions options) async {
        if (options.source == Source.server) {
          throw FirebaseException(
              plugin: 'cloud_firestore', code: 'unavailable');
        }
        return (
          exists: true,
          isFromCache: true,
          data: <String, dynamic>{
            'barrioId': barrioId,
            'estadoOperativo': 'sin_seguimiento_en_vivo',
            'estadoConfirmacion': 'no_confirmado',
            'fuente': RecorridoFixture.fuenteEjemplo,
            'actualizadoEl': Timestamp.fromDate(actualizado),
            'activo': true,
          },
        );
      },
    );

    final EstadoConsultaRecorrido resultado = await repo.consultarPorBarrio(
      barrioId: 'la-pradera',
      nombreBarrio: 'La Pradera',
    );

    expect(resultado, isA<RecorridoSinSeguimientoPublicado>());
    final RecorridoSinSeguimientoPublicado sinSeguimiento =
        resultado as RecorridoSinSeguimientoPublicado;
    expect(sinSeguimiento.origenPublicacion, OrigenDato.cache);
    expect(sinSeguimiento.fiabilidadPublicacion, Fiabilidad.noConfirmado);
    expect(sinSeguimiento.fuentePublicacion, RecorridoFixture.fuenteEjemplo);
    expect(sinSeguimiento.actualizadoElPublicacion, actualizado);
  });

  test(
      'timeout de 10 s cae a caché si existe o a RecorridoError(tiempoAgotado)',
      () async {
    final RecorridoOficialFirestore repoConCache = RecorridoOficialFirestore(
      obtenerFirestore: () => FakeFirebaseFirestore(),
      reloj: _RelojFijo(ahora),
      timeout: const Duration(milliseconds: 20),
      lector: (String barrioId, GetOptions options) async {
        if (options.source == Source.server) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        return (
          exists: true,
          isFromCache: true,
          data: <String, dynamic>{
            'barrioId': barrioId,
            'estadoOperativo': 'en_recorrido',
            'estadoConfirmacion': 'confirmado',
            'fuente': RecorridoFixture.fuenteEjemplo,
            'actualizadoEl': Timestamp.fromDate(
              ahora.subtract(const Duration(hours: 3)),
            ),
            'activo': true,
          },
        );
      },
    );

    final EstadoConsultaRecorrido desdeCache =
        await repoConCache.consultarPorBarrio(
      barrioId: 'jipiro',
      nombreBarrio: 'Jipiro',
    );
    expect(desdeCache, isA<RecorridoPublicadoDisponible>());
    final RecorridoPublicadoDisponible disp =
        desdeCache as RecorridoPublicadoDisponible;
    expect(disp.publicacion.origen, OrigenDato.cache);
    expect(disp.publicacion.fiabilidad, Fiabilidad.vencido);

    final RecorridoOficialFirestore repoSinCache = RecorridoOficialFirestore(
      obtenerFirestore: () => FakeFirebaseFirestore(),
      reloj: _RelojFijo(ahora),
      timeout: const Duration(milliseconds: 20),
      lector: (String barrioId, GetOptions options) async {
        if (options.source == Source.server) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        return (exists: false, data: null, isFromCache: true);
      },
    );

    final EstadoConsultaRecorrido errorTimeout =
        await repoSinCache.consultarPorBarrio(
      barrioId: 'jipiro',
      nombreBarrio: 'Jipiro',
    );
    expect(errorTimeout, isA<RecorridoError>());
    expect((errorTimeout as RecorridoError).mensajeServicioAgotado, isTrue);
  });

  test('unavailable sin caché retorna RecorridoSinConexionSinDatos', () async {
    final RecorridoOficialFirestore repo = RecorridoOficialFirestore(
      obtenerFirestore: () => FakeFirebaseFirestore(),
      reloj: _RelojFijo(ahora),
      lector: (String barrioId, GetOptions options) async {
        if (options.source == Source.server) {
          throw FirebaseException(
              plugin: 'cloud_firestore', code: 'unavailable');
        }
        return (exists: false, data: null, isFromCache: true);
      },
    );

    final EstadoConsultaRecorrido resultado = await repo.consultarPorBarrio(
      barrioId: 'san-sebastian',
      nombreBarrio: 'San Sebastián',
    );
    expect(resultado, isA<RecorridoSinConexionSinDatos>());
  });

  test('clasifica correctamente incompleto y noConfirmado', () async {
    final FakeFirebaseFirestore fakeDb = FakeFirebaseFirestore();
    await fakeDb
        .collection('estados_recorrido')
        .doc('daniel-alvarez')
        .set(<String, dynamic>{
      'barrioId': 'daniel-alvarez',
      'estadoOperativo': 'en_recorrido',
      'estadoConfirmacion': 'confirmado',
      'fuente': null,
      'actualizadoEl': null,
      'activo': true,
    });
    await fakeDb
        .collection('estados_recorrido')
        .doc('motupe-norte')
        .set(<String, dynamic>{
      'barrioId': 'motupe-norte',
      'estadoOperativo': 'en_recorrido',
      'estadoConfirmacion': 'no_confirmado',
      'fuente': RecorridoFixture.fuenteEjemplo,
      'actualizadoEl': Timestamp.fromDate(ahora),
      'activo': true,
    });

    final RecorridoOficialFirestore repo = RecorridoOficialFirestore(
      obtenerFirestore: () => fakeDb,
      reloj: _RelojFijo(ahora),
    );

    final RecorridoPublicadoDisponible incompleto =
        await repo.consultarPorBarrio(
      barrioId: 'daniel-alvarez',
      nombreBarrio: 'Daniel Álvarez',
    ) as RecorridoPublicadoDisponible;
    expect(incompleto.publicacion.fiabilidad, Fiabilidad.incompleto);

    final RecorridoPublicadoDisponible noConf = await repo.consultarPorBarrio(
      barrioId: 'motupe-norte',
      nombreBarrio: 'Motupe Norte',
    ) as RecorridoPublicadoDisponible;
    expect(noConf.publicacion.fiabilidad, Fiabilidad.noConfirmado);
  });
}
