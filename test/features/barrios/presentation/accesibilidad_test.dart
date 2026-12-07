import 'package:ecoruta_loja/app.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fixtures/barrios_fixture.dart';

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

class _FakeRepo implements CatalogoBarriosRepository {
  _FakeRepo(this.estado);
  final EstadoConsultaBarrio estado;

  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() async => estado;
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

  testWidgets(
      'mantiene legibilidad sin desbordes con textScaler 2.0 y áreas táctiles >= 48 dp',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          relojProvider.overrideWithValue(
            _RelojFijo(BarriosFixture.fechaReferencia),
          ),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            _FakeRepo(
              ConsultaDisponible(
                barrios: <BarrioConsultado>[
                  BarriosFixture.consultar(
                    BarriosFixture.sanSebastian,
                    origen: OrigenDato.cache,
                  ),
                  BarriosFixture.consultar(
                    BarriosFixture.vencido,
                    origen: OrigenDato.cache,
                  ),
                ],
                origen: OrigenDato.cache,
              ),
            ),
          ),
          horarioBarriosRepositoryProvider
              .overrideWithValue(_FakeHorarioRepo()),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final Size reintentarListaSize =
        tester.getSize(find.byKey(const Key('boton_reintentar_cache_lista')));
    expect(reintentarListaSize.height, greaterThanOrEqualTo(48.0));

    final Finder itemSanSebastian =
        find.byKey(const Key('item_barrio_san-sebastian'));
    await tester.scrollUntilVisible(
      itemSanSebastian,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final Size itemSize = tester.getSize(itemSanSebastian);
    expect(itemSize.height, greaterThanOrEqualTo(48.0));

    await tester.tap(itemSanSebastian);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final Size reintentarActivoSize =
        tester.getSize(find.byKey(const Key('boton_reintentar_cache_activo')));
    expect(reintentarActivoSize.height, greaterThanOrEqualTo(48.0));

    final Finder botonCambiar = find.byKey(const Key('boton_cambiar_barrio'));
    await tester.scrollUntilVisible(
      botonCambiar,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final Size cambiarSize = tester.getSize(botonCambiar);
    expect(cambiarSize.height, greaterThanOrEqualTo(48.0));
  });
}
