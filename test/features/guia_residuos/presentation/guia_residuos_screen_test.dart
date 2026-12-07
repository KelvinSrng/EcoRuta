import 'dart:async';

import 'package:ecoruta_loja/app.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/guia_residuos/application/providers.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/estado_guia_residuos.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/filtro_guia_inicial.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/guia_residuos_repository.dart';
import 'package:ecoruta_loja/features/guia_residuos/presentation/guia_residuos_screen.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
  _FakeHorarioRepo(this._fn);
  final Future<EstadoHorarioBarrio> Function(String barrioId) _fn;

  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) =>
      _fn(barrioId);
}

class _FakeGuiaRepo implements GuiaResiduosRepository {
  _FakeGuiaRepo(this._fn);
  final Future<EstadoGuiaResiduos> Function() _fn;

  @override
  Future<EstadoGuiaResiduos> consultarGuia() => _fn();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  Future<void> montarApp(
    WidgetTester tester, {
    required GuiaResiduosRepository guiaRepo,
    CatalogoBarriosRepository? catalogoRepo,
    HorarioBarriosRepository? horarioRepo,
    Map<String, Object> prefsIniciales = const <String, Object>{},
  }) async {
    SharedPreferences.setMockInitialValues(prefsIniciales);
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          relojProvider.overrideWithValue(
            _RelojFijo(HorariosFixture.fechaReferenciaUtc),
          ),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            catalogoRepo ??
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
          horarioBarriosRepositoryProvider.overrideWithValue(
            horarioRepo ??
                _FakeHorarioRepo(
                  (_) async => HorarioDisponible(
                    horario:
                        HorariosFixture.consultar(HorariosFixture.sanSebastian),
                  ),
                ),
          ),
          guiaResiduosRepositoryProvider.overrideWithValue(guiaRepo),
        ],
        child: const EcoRutaApp(),
      ),
    );
  }

  testWidgets(
      'US1: abre guía general sin elegir barrio, expande categoría, oculta listas noConfirmado y respeta sección especial',
      (WidgetTester tester) async {
    await montarApp(
      tester,
      guiaRepo: _FakeGuiaRepo(
        () async => GuiaDisponible(
          guia: GuiaResiduosFixture.guiaCompleta(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Finder btnSinBarrio =
        find.byKey(const Key('boton_abrir_guia_sin_barrio'));
    expect(btnSinBarrio, findsOneWidget);
    await tester.ensureVisible(btnSinBarrio);
    await tester.tap(btnSinBarrio);
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.guiaResiduosTitulo), findsOneWidget);
    expect(find.byKey(const Key('tarjeta_guia_funda_verde')), findsOneWidget);
    expect(find.byKey(const Key('tarjeta_guia_funda_azul')), findsOneWidget);
    expect(find.byKey(const Key('tarjeta_guia_funda_negra')), findsOneWidget);
    expect(find.byKey(const Key('tarjeta_manejo_especial')), findsOneWidget);

    // Regla Q2: categoría no_confirmado no expone listas ni indicaciones.
    final Finder cardNoConf =
        find.byKey(const Key('tarjeta_guia_funda_blanca-piloto'));
    await tester.ensureVisible(cardNoConf);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: cardNoConf,
        matching: find.text(TextosEs.categoriaNoConfirmadaAviso),
      ),
      findsOneWidget,
    );
    expect(find.text('Ítem preliminar oculto'), findsNothing);
    expect(find.text('Exclusión preliminar oculta'), findsNothing);

    // Expande Funda verde y valida Sí va / No va + trazabilidad.
    final Finder headerVerde =
        find.byKey(const Key('cabecera_guia_funda_verde'));
    await tester.ensureVisible(headerVerde);
    await tester.tap(headerVerde);
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.residuosSiVanTitulo), findsOneWidget);
    expect(find.text(TextosEs.residuosNoVanTitulo), findsOneWidget);
    expect(find.text('Cáscaras de frutas y verduras'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('tarjeta_guia_funda_verde')),
        matching: find.text(
          TextosEs.fuenteLabel(GuiaResiduosFixture.fuenteEjemplo),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'US1 contextual: abre guía desde funda de 002 y muestra aviso ante funda nueva sin guía',
      (WidgetTester tester) async {
    await montarApp(
      tester,
      prefsIniciales: <String, Object>{
        'ecoruta.barrio_activo.v1':
            '{"barrioId":"san-sebastian","nombreRespaldo":"San Sebastián","seleccionadoEl":"2026-11-20T12:00:00.000Z"}',
      },
      guiaRepo: _FakeGuiaRepo(
        () async => GuiaDisponible(
          guia: GuiaResiduosFixture.guiaCompleta(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('boton_abrir_guia_activo')), findsOneWidget);

    final Finder badgeProxima = find.byKey(const Key('badge_funda_proxima'));
    await tester.ensureVisible(badgeProxima);
    await tester.tap(badgeProxima);
    await tester.pumpAndSettle();

    // En fechaReferenciaUtc, la próxima de San Sebastián es Funda negra.
    expect(find.text('Papel higiénico y pañales desechables'), findsOneWidget);

    // Verifica banner de funda sin guía al abrir filtro no catalogado.
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: <Override>[
          guiaResiduosRepositoryProvider.overrideWithValue(
            _FakeGuiaRepo(
              () async => GuiaDisponible(
                guia: GuiaResiduosFixture.guiaCompleta(),
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: <Locale>[Locale('es', 'EC')],
          home: GuiaResiduosScreen(
            filtroInicial: FiltroGuiaInicial(
              claveColorFunda: 'morada',
              nombreFunda: 'Funda morada piloto',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('banner_contextual_funda_sin_guia')),
      findsOneWidget,
    );
    expect(
      find.text(TextosEs.contextualFundaSinGuia('Funda morada piloto')),
      findsOneWidget,
    );
  });

  testWidgets(
      'US2: busca residuos con tolerancia, destaca manejo especial, oculta funda en noConfirmado y no inventa',
      (WidgetTester tester) async {
    await montarApp(
      tester,
      guiaRepo: _FakeGuiaRepo(
        () async => GuiaDisponible(
          guia: GuiaResiduosFixture.guiaCompleta(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('boton_abrir_guia_sin_barrio')));
    await tester.pumpAndSettle();

    final Finder buscador = find.byKey(const Key('campo_busqueda_residuo'));
    await tester.enterText(buscador, '  CASCARAS ');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tarjeta_residuo_cascaras-fruta')),
        findsOneWidget);
    expect(find.text('Funda verde (orgánicos)'), findsOneWidget);

    await tester.enterText(buscador, 'pilas');
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('tarjeta_residuo_pilas-usadas')), findsOneWidget);
    expect(find.text(TextosEs.manejoEspecialBadge), findsOneWidget);

    await tester.enterText(buscador, 'capsulas');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('tarjeta_residuo_capsulas-cafe')),
      findsOneWidget,
    );
    expect(find.text('Funda preliminar que no debe mostrarse'), findsNothing);
    expect(find.text('Nota preliminar que no debe mostrarse.'), findsNothing);

    await tester.enterText(buscador, 'termo roto');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('estado_busqueda_residuo_vacio')),
      findsOneWidget,
    );
    expect(
      find.text(TextosEs.busquedaResiduoSinConfirmacion('termo roto')),
      findsOneWidget,
    );

    await tester.tap(find.text(TextosEs.limpiarBusqueda).first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tarjeta_guia_funda_verde')), findsOneWidget);
  });

  testWidgets(
      'US3: cubre cargando con liveRegion, sin conexión, timeout, vacío y caché vencida >90 días',
      (WidgetTester tester) async {
    final Completer<EstadoGuiaResiduos> cargaInicial =
        Completer<EstadoGuiaResiduos>();
    int paso = 0;

    await montarApp(
      tester,
      guiaRepo: _FakeGuiaRepo(() {
        final int actual = paso++;
        switch (actual) {
          case 0:
            return cargaInicial.future;
          case 1:
            return Future<EstadoGuiaResiduos>.value(
              const GuiaError(tipo: TipoError.tiempoAgotado),
            );
          case 2:
            return Future<EstadoGuiaResiduos>.value(
              const GuiaCatalogoVacio(origen: OrigenDato.servidor),
            );
          default:
            return Future<EstadoGuiaResiduos>.value(
              GuiaDisponible(
                guia: GuiaResiduosFixture.guiaCompleta(
                  origen: OrigenDato.cache,
                  incluirVencida: true,
                ),
              ),
            );
        }
      }),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('boton_abrir_guia_sin_barrio')));
    await tester.pump();
    await tester.pump();

    final SemanticsHandle handle = tester.ensureSemantics();
    expect(find.byKey(const Key('estado_guia_cargando')), findsOneWidget);
    final SemanticsNode nodo =
        tester.getSemantics(find.byKey(const Key('estado_guia_cargando')));
    expect(nodo.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
    handle.dispose();

    cargaInicial.complete(const GuiaSinConexionSinDatos());
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.guiaSinConexionSinDatos), findsOneWidget);

    await tester.tap(find.text(TextosEs.reintentar));
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.guiaErrorTiempoAgotado), findsOneWidget);

    await tester.tap(find.text(TextosEs.reintentar));
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.guiaCatalogoVacio), findsOneWidget);

    await tester.tap(find.text(TextosEs.reintentar));
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.indicadorCache), findsAtLeastNWidgets(1));
    expect(find.text(TextosEs.indicadorVencido), findsAtLeastNWidgets(1));

    await tester.enterText(
      find.byKey(const Key('campo_busqueda_residuo')),
      'vidrio',
    );
    await tester.pumpAndSettle();

    final Finder cardVidrio =
        find.byKey(const Key('tarjeta_residuo_vidrio-vencido'));
    expect(cardVidrio, findsOneWidget);
    expect(
      find.descendant(
        of: cardVidrio,
        matching: find.text('Actualizado el 1 de junio de 2026'),
      ),
      findsOneWidget,
    );
  });
}
