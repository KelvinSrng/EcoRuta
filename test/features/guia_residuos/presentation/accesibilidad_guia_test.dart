import 'package:ecoruta_loja/app.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/guia_residuos/application/providers.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/estado_guia_residuos.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/guia_residuos_repository.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fixtures/barrios_fixture.dart';
import '../../../fixtures/guia_residuos_fixture.dart';
import '../../../fixtures/horarios_fixture.dart';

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

class _FakeHorarioRepo implements HorarioBarriosRepository {
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async =>
      HorarioDisponible(
        horario: HorariosFixture.consultar(HorariosFixture.sanSebastian),
      );
}

class _FakeGuiaRepo implements GuiaResiduosRepository {
  @override
  Future<EstadoGuiaResiduos> consultarGuia() async => GuiaDisponible(
        guia: GuiaResiduosFixture.guiaCompleta(origen: OrigenDato.cache),
      );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  testWidgets(
      'guía de residuos permanece legible sin desbordes con textScaler 2.0 en 320x640 y áreas táctiles >= 48 dp',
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
            _RelojFijo(HorariosFixture.fechaReferenciaUtc),
          ),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            _FakeCatalogoRepo(
              ConsultaDisponible(
                barrios: <BarrioConsultado>[
                  BarriosFixture.consultar(
                    BarriosFixture.sanSebastian,
                    ahora: HorariosFixture.fechaReferenciaUtc,
                  ),
                ],
                origen: OrigenDato.servidor,
              ),
            ),
          ),
          horarioBarriosRepositoryProvider
              .overrideWithValue(_FakeHorarioRepo()),
          guiaResiduosRepositoryProvider.overrideWithValue(_FakeGuiaRepo()),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final Finder btnGuiaSinBarrio =
        find.byKey(const Key('boton_abrir_guia_sin_barrio'));
    await tester.ensureVisible(btnGuiaSinBarrio);
    await tester.pumpAndSettle();
    expect(tester.getSize(btnGuiaSinBarrio).height, greaterThanOrEqualTo(48.0));

    await tester.tap(btnGuiaSinBarrio);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final Finder btnReintentar = find.byKey(const Key('boton_reintentar_guia'));
    expect(tester.getSize(btnReintentar).height, greaterThanOrEqualTo(48.0));

    final Finder headerVerde =
        find.byKey(const Key('cabecera_guia_funda_verde'));
    await tester.ensureVisible(headerVerde);
    await tester.pumpAndSettle();
    expect(tester.getSize(headerVerde).height, greaterThanOrEqualTo(48.0));

    await tester.tap(headerVerde);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final Finder buscador = find.byKey(const Key('campo_busqueda_residuo'));
    await tester.ensureVisible(buscador);
    await tester.enterText(buscador, 'pilas');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
        find.byKey(const Key('tarjeta_residuo_pilas-usadas')), findsOneWidget);
  });
}
