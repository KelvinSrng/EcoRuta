import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/fiabilidad.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/guia_residuos/data/catalogo_guia_firestore.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/estado_guia_residuos.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/filtro_guia_inicial.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/guia_consultada.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/guia_funda.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/residuo_clasificado.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/guia_residuos_fixture.dart';

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

void main() {
  group('FiltroGuiaInicial contextual', () {
    test('empareja por claveColorFunda y cae a nombreFunda normalizado', () {
      final GuiaConsultada guia = GuiaResiduosFixture.guiaCompleta();

      final ResultadoFiltroContextual porClave = resolverCategoriaContextual(
        const FiltroGuiaInicial(
          claveColorFunda: 'azul',
          nombreFunda: 'Nombre distinto',
        ),
        guia.categorias,
      );
      expect(porClave, isA<ContextualCategoriaConfirmada>());
      expect(
        (porClave as ContextualCategoriaConfirmada).categoria.categoria.id,
        'azul',
      );

      final ResultadoFiltroContextual porNombre = resolverCategoriaContextual(
        const FiltroGuiaInicial(
          claveColorFunda: 'otra',
          nombreFunda: '  FUNDA VERDE (ORGANICOS) ',
        ),
        guia.categorias,
      );
      expect(porNombre, isA<ContextualCategoriaConfirmada>());
      expect(
        (porNombre as ContextualCategoriaConfirmada).categoria.categoria.id,
        'verde',
      );
    });

    test(
        'detecta categoría no_confirmado y no extrapola funda nueva desconocida',
        () {
      final GuiaConsultada guia = GuiaResiduosFixture.guiaCompleta();

      final ResultadoFiltroContextual noConf = resolverCategoriaContextual(
        const FiltroGuiaInicial(
          claveColorFunda: 'blanca',
          nombreFunda: 'Funda blanca (piloto)',
        ),
        guia.categorias,
      );
      expect(noConf, isA<ContextualCategoriaNoConfirmada>());

      final ResultadoFiltroContextual desconocida = resolverCategoriaContextual(
        const FiltroGuiaInicial(
          claveColorFunda: 'morada',
          nombreFunda: 'Funda morada nueva',
        ),
        guia.categorias,
      );
      expect(desconocida, isA<ContextualFundaSinGuia>());
      expect(
        (desconocida as ContextualFundaSinGuia).nombreFunda,
        'Funda morada nueva',
      );
    });
  });

  group('CatalogoGuiaFirestore', () {
    test(
        'lee categorías y residuos activos desde servidor y construye sección especial',
        () async {
      final FakeFirebaseFirestore fakeDb = FakeFirebaseFirestore();
      await fakeDb.collection('guia_fundas').doc('verde').set(<String, dynamic>{
        'nombreFunda': 'Funda verde (orgánicos)',
        'claveColorFunda': 'verde',
        'esManejoEspecial': false,
        'orden': 1,
        'residuosIncluidos': <String>['Cáscaras'],
        'residuosExcluidos': <String>['Plásticos'],
        'estadoConfirmacion': 'confirmado',
        'fuente': GuiaResiduosFixture.fuenteEjemplo,
        'actualizadoEl': Timestamp.fromDate(DateTime.utc(2026, 11, 15, 12)),
        'activo': true,
      });
      await fakeDb
          .collection('residuos_clasificados')
          .doc('pilas')
          .set(<String, dynamic>{
        'nombre': 'Pilas usadas',
        'palabrasClave': <String>['pilas', 'baterias'],
        'disposicion': 'manejo_especial',
        'nota': 'No depositar en fundas comunes.',
        'estadoConfirmacion': 'confirmado',
        'fuente': GuiaResiduosFixture.fuenteEjemplo,
        'actualizadoEl': Timestamp.fromDate(DateTime.utc(2026, 11, 15, 12)),
        'activo': true,
      });

      final CatalogoGuiaFirestore repo = CatalogoGuiaFirestore(
        firestore: fakeDb,
        reloj: _RelojFijo(GuiaResiduosFixture.fechaReferenciaUtc),
      );

      final EstadoGuiaResiduos estado = await repo.consultarGuia();
      expect(estado, isA<GuiaDisponible>());

      final GuiaConsultada guia = (estado as GuiaDisponible).guia;
      expect(guia.origen, OrigenDato.servidor);
      expect(guia.categorias.length, 1);
      expect(guia.residuos.length, 1);
      expect(guia.seccionEspecial, isNotNull);
      expect(guia.seccionEspecial!.items.first.residuo.id, 'pilas');
    });

    test(
        'omite sección especial cuando no existen categorías ni ítems especiales',
        () {
      final CategoriaEspecialConsultada? especial = construirSeccionEspecial(
        categoriasEspeciales: const <CategoriaGuiaConsultada>[],
        residuosEspeciales: const <ResiduoConsultado>[],
        origen: OrigenDato.servidor,
      );
      expect(especial, isNull);
    });

    test(
        'devuelve GuiaCatalogoVacio cuando servidor responde 0 registros activos',
        () async {
      final CatalogoGuiaFirestore repo = CatalogoGuiaFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(GuiaResiduosFixture.fechaReferenciaUtc),
        lector: (_) async => (
          categorias: const <({String id, Map<String, dynamic> data})>[],
          residuos: const <({String id, Map<String, dynamic> data})>[],
          isFromCache: false,
        ),
      );

      final EstadoGuiaResiduos estado = await repo.consultarGuia();
      expect(estado, isA<GuiaCatalogoVacio>());
      expect((estado as GuiaCatalogoVacio).origen, OrigenDato.servidor);
    });

    test(
        'usa respaldo Source.cache ante TimeoutException y unavailable; devuelve error si caché vacía',
        () async {
      final CatalogoGuiaFirestore repoCache = CatalogoGuiaFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(GuiaResiduosFixture.fechaReferenciaUtc),
        lector: (GetOptions options) async {
          if (options.source == Source.server) {
            throw TimeoutException('Tiempo agotado');
          }
          return (
            categorias: <({String id, Map<String, dynamic> data})>[
              (
                id: 'verde',
                data: <String, dynamic>{
                  'nombreFunda': 'Funda verde (orgánicos)',
                  'claveColorFunda': 'verde',
                  'esManejoEspecial': false,
                  'orden': 1,
                  'residuosIncluidos': <String>['Cáscaras'],
                  'residuosExcluidos': <String>['Plásticos'],
                  'estadoConfirmacion': 'confirmado',
                  'fuente': GuiaResiduosFixture.fuenteEjemplo,
                  'actualizadoEl': DateTime.utc(2026, 11, 15, 12),
                  'activo': true,
                },
              ),
            ],
            residuos: const <({String id, Map<String, dynamic> data})>[],
            isFromCache: true,
          );
        },
      );

      final EstadoGuiaResiduos estadoCache = await repoCache.consultarGuia();
      expect(estadoCache, isA<GuiaDisponible>());
      expect((estadoCache as GuiaDisponible).guia.origen, OrigenDato.cache);
      expect(estadoCache.guia.fiabilidadGeneral, Fiabilidad.vigente);

      final CatalogoGuiaFirestore repoSinConexion = CatalogoGuiaFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(GuiaResiduosFixture.fechaReferenciaUtc),
        lector: (GetOptions options) async {
          if (options.source == Source.server) {
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'unavailable',
            );
          }
          return (
            categorias: const <({String id, Map<String, dynamic> data})>[],
            residuos: const <({String id, Map<String, dynamic> data})>[],
            isFromCache: true,
          );
        },
      );

      final EstadoGuiaResiduos sinDatos = await repoSinConexion.consultarGuia();
      expect(sinDatos, isA<GuiaSinConexionSinDatos>());

      final CatalogoGuiaFirestore repoTimeout = CatalogoGuiaFirestore(
        firestore: FakeFirebaseFirestore(),
        reloj: _RelojFijo(GuiaResiduosFixture.fechaReferenciaUtc),
        lector: (_) async => throw TimeoutException('10s'),
      );

      final EstadoGuiaResiduos errorTimeout = await repoTimeout.consultarGuia();
      expect(errorTimeout, isA<GuiaError>());
      expect((errorTimeout as GuiaError).tipo, TipoError.tiempoAgotado);
    });
  });
}
