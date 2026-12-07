import 'package:ecoruta_loja/app.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/barrios/presentation/barrio_activo_screen.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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

  testWidgets('persiste el barrio guardado y permite cambiarlo',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1':
          '{"barrioId":"san-sebastian","nombreRespaldo":"San Sebastián","seleccionadoEl":"2026-11-20T12:00:00.000Z"}',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final _FakeRepo repo = _FakeRepo(
      ConsultaDisponible(
        barrios: <BarrioConsultado>[
          BarriosFixture.consultar(BarriosFixture.sanSebastian),
          BarriosFixture.consultar(BarriosFixture.jipiro),
        ],
        origen: OrigenDato.servidor,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          relojProvider.overrideWithValue(
            _RelojFijo(BarriosFixture.fechaReferencia),
          ),
          catalogoBarriosRepositoryProvider.overrideWithValue(repo),
          horarioBarriosRepositoryProvider
              .overrideWithValue(_FakeHorarioRepo()),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('San Sebastián'), findsOneWidget);

    final Finder botonCambiar = find.byKey(const Key('boton_cambiar_barrio'));
    await tester.ensureVisible(botonCambiar);
    await tester.pumpAndSettle();
    await tester.tap(botonCambiar);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('item_barrio_jipiro')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('titulo_barrio_activo')), findsOneWidget);
    expect(find.text('Jipiro'), findsOneWidget);
    expect(
      prefs.getString('ecoruta.barrio_activo.v1'),
      contains('"barrioId":"jipiro"'),
    );
  });

  testWidgets(
      'muestra Barrio ya no vigente sin datos anteriores y conserva preferencia',
      (WidgetTester tester) async {
    const String valorPrevio =
        '{"barrioId":"retirado","nombreRespaldo":"Barrio Antiguo","seleccionadoEl":"2026-11-20T12:00:00.000Z"}';
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1': valorPrevio,
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            _FakeRepo(
              ConsultaDisponible(
                barrios: <BarrioConsultado>[
                  BarriosFixture.consultar(BarriosFixture.jipiro),
                ],
                origen: OrigenDato.servidor,
              ),
            ),
          ),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.barrioYaNoVigenteTitulo), findsOneWidget);
    expect(
      find.text(TextosEs.barrioYaNoVigenteSubtitulo('Barrio Antiguo')),
      findsOneWidget,
    );
    expect(find.text(TextosEs.elegirOtroBarrio), findsOneWidget);
    expect(find.byKey(const Key('texto_fuente_barrio')), findsNothing);
    expect(find.byKey(const Key('texto_actualizado_barrio')), findsNothing);
    expect(prefs.getString('ecoruta.barrio_activo.v1'), valorPrevio);
  });

  testWidgets('guardia de ruta en BarrioActivoScreen cuando no hay selección',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            _FakeRepo(
              ConsultaDisponible(
                barrios: <BarrioConsultado>[
                  BarriosFixture.consultar(BarriosFixture.jipiro),
                ],
                origen: OrigenDato.servidor,
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: <Locale>[Locale('es', 'EC')],
          home: BarrioActivoScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.funcionesDependientesSinBarrio), findsOneWidget);
    expect(find.text(TextosEs.elegirBarrio), findsOneWidget);
  });
}
