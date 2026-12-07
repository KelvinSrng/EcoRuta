import 'dart:async';

import 'package:ecoruta_loja/app.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/barrios/domain/preferencia_barrio_store.dart';
import 'package:ecoruta_loja/features/barrios/domain/preferencia_barrio_usuario.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../../fixtures/barrios_fixture.dart';

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

class _FakeCatalogoRepo implements CatalogoBarriosRepository {
  _FakeCatalogoRepo(this.estado);
  final EstadoConsultaBarrio estado;

  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() async => estado;
}

class _StoreMemoria implements PreferenciaBarrioStore {
  PreferenciaBarrioUsuario? guardada;

  @override
  Future<void> borrar() async {
    guardada = null;
  }

  @override
  Future<void> guardar(PreferenciaBarrioUsuario preferencia) async {
    guardada = preferencia;
  }

  @override
  Future<PreferenciaBarrioUsuario?> leer() async => guardada;
}

class _StoreLento implements PreferenciaBarrioStore {
  final Completer<void> completer = Completer<void>();
  int llamadasGuardar = 0;
  PreferenciaBarrioUsuario? guardada;

  @override
  Future<void> borrar() async {
    guardada = null;
  }

  @override
  Future<void> guardar(PreferenciaBarrioUsuario preferencia) async {
    llamadasGuardar++;
    await completer.future;
    guardada = preferencia;
  }

  @override
  Future<PreferenciaBarrioUsuario?> leer() async => guardada;
}

class _FakeHorarioRepo implements HorarioBarriosRepository {
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async =>
      HorarioSinPublicar(barrioId: barrioId);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  Widget construirApp({
    required CatalogoBarriosRepository repo,
    required PreferenciaBarrioStore store,
  }) {
    return ProviderScope(
      overrides: <Override>[
        relojProvider.overrideWithValue(
          _RelojFijo(BarriosFixture.fechaReferencia),
        ),
        catalogoBarriosRepositoryProvider.overrideWithValue(repo),
        preferenciaBarrioStoreProvider.overrideWithValue(store),
        horarioBarriosRepositoryProvider.overrideWithValue(_FakeHorarioRepo()),
      ],
      child: const EcoRutaApp(),
    );
  }

  testWidgets(
      'entra directo a selección sin cuenta ni GPS, filtra, selecciona y anuncia Semantics',
      (WidgetTester tester) async {
    final List<BarrioConsultado> lista = <BarrioConsultado>[
      BarriosFixture.consultar(BarriosFixture.sanSebastian),
      BarriosFixture.consultar(BarriosFixture.jipiro),
      BarriosFixture.consultar(BarriosFixture.laPraderaSinParroquia),
    ];
    final _StoreMemoria store = _StoreMemoria();

    await tester.pumpWidget(
      construirApp(
        repo: _FakeCatalogoRepo(
          ConsultaDisponible(barrios: lista, origen: OrigenDato.servidor),
        ),
        store: store,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.seleccionTitulo), findsOneWidget);
    expect(find.text(TextosEs.avisoSinPermisoUbicacion), findsOneWidget);
    expect(
        find.byKey(const Key('banner_funciones_sin_barrio')), findsOneWidget);

    // Verifica Semantics con y sin parroquia.
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(
        TextosEs.itemBarrioSemantics(
          nombreOficial: 'San Sebastián',
          parroquia: 'San Sebastián',
          estado: TextosEs.indicadorVigente,
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        TextosEs.itemBarrioSemantics(
          nombreOficial: 'La Pradera',
          parroquia: null,
          estado: TextosEs.indicadorVigente,
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();

    // Búsqueda tolerante a tildes, espacios y mayúsculas.
    await tester.enterText(
      find.byKey(const Key('campo_busqueda_barrio')),
      '  SAN SEBASTIAN ',
    );
    await tester.pumpAndSettle();

    expect(find.text('San Sebastián'), findsOneWidget);
    expect(find.text('Jipiro'), findsNothing);

    // Selecciona el barrio y verifica ficha activa con trazabilidad.
    await tester.tap(find.byKey(const Key('item_barrio_san-sebastian')));
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.barrioActivoTitulo), findsOneWidget);
    expect(find.byKey(const Key('titulo_barrio_activo')), findsOneWidget);
    expect(find.text('Parroquia: San Sebastián'), findsOneWidget);
    expect(
      find.text(TextosEs.fuenteLabel(BarriosFixture.fuenteEjemplo)),
      findsOneWidget,
    );
    expect(find.text('Actualizado el 15 de noviembre de 2026'), findsOneWidget);
    expect(find.text(TextosEs.indicadorVigente), findsOneWidget);
  });

  testWidgets('ignora toques repetidos mientras guarda la selección',
      (WidgetTester tester) async {
    final _StoreLento storeLento = _StoreLento();
    final List<BarrioConsultado> lista = <BarrioConsultado>[
      BarriosFixture.consultar(BarriosFixture.jipiro),
    ];

    await tester.pumpWidget(
      construirApp(
        repo: _FakeCatalogoRepo(
          ConsultaDisponible(barrios: lista, origen: OrigenDato.servidor),
        ),
        store: storeLento,
      ),
    );
    await tester.pumpAndSettle();

    final Finder item = find.byKey(const Key('item_barrio_jipiro'));
    await tester.tap(item);
    await tester.pump();
    await tester.tap(item, warnIfMissed: false);
    await tester.pump();

    expect(storeLento.llamadasGuardar, 1);

    storeLento.completer.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('titulo_barrio_activo')), findsOneWidget);
  });
}
