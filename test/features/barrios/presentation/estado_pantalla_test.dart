import 'package:ecoruta_loja/app.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

class _RepoSecuencial implements CatalogoBarriosRepository {
  _RepoSecuencial(this.estados);
  final List<EstadoConsultaBarrio> estados;
  int _indice = 0;

  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() async {
    final EstadoConsultaBarrio actual =
        estados[_indice < estados.length ? _indice : estados.length - 1];
    _indice++;
    return actual;
  }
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

  Future<void> montarApp(
    WidgetTester tester, {
    required CatalogoBarriosRepository repo,
    Map<String, Object> prefsIniciales = const <String, Object>{},
  }) async {
    SharedPreferences.setMockInitialValues(prefsIniciales);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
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
  }

  testWidgets(
      'muestra sin conexión sin datos, error y catálogo vacío con reintentar',
      (WidgetTester tester) async {
    final _RepoSecuencial repo = _RepoSecuencial(<EstadoConsultaBarrio>[
      const ConsultaSinConexionSinDatos(),
      const ConsultaError(tipo: TipoError.tiempoAgotado),
      const ConsultaError(tipo: TipoError.servicio),
      const ConsultaCatalogoVacio(origen: OrigenDato.servidor),
    ]);

    await montarApp(tester, repo: repo);

    final SemanticsHandle handle = tester.ensureSemantics();
    expect(find.text(TextosEs.sinConexionSinDatos), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    final SemanticsNode nodo = tester
        .getSemantics(find.byKey(const Key('estado_sin_conexion_sin_datos')));
    expect(nodo.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
    handle.dispose();

    await tester.tap(find.text(TextosEs.reintentar));
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.errorTiempoAgotado), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);

    await tester.tap(find.text(TextosEs.reintentar));
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.errorServicio), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    await tester.tap(find.text(TextosEs.reintentar));
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.catalogoVacio), findsOneWidget);
    expect(find.byIcon(Icons.location_city_outlined), findsOneWidget);
  });

  testWidgets(
      'muestra doble etiqueta en caché + vencido/no confirmado/incompleto y limpia búsqueda',
      (WidgetTester tester) async {
    final _RepoSecuencial repo = _RepoSecuencial(<EstadoConsultaBarrio>[
      ConsultaDisponible(
        barrios: <BarrioConsultado>[
          BarriosFixture.consultar(
            BarriosFixture.vencido,
            origen: OrigenDato.cache,
          ),
          BarriosFixture.consultar(
            BarriosFixture.noConfirmado,
            origen: OrigenDato.cache,
          ),
          BarriosFixture.consultar(
            BarriosFixture.incompleto,
            origen: OrigenDato.cache,
          ),
        ],
        origen: OrigenDato.cache,
      ),
    ]);

    await montarApp(
      tester,
      repo: repo,
      prefsIniciales: <String, Object>{
        'ecoruta.barrio_activo.v1':
            '{"barrioId":"barrio-vencido","nombreRespaldo":"Las Pitas","seleccionadoEl":"2026-11-20T12:00:00.000Z"}',
      },
    );

    expect(find.text(TextosEs.indicadorCache), findsOneWidget);
    expect(find.text(TextosEs.indicadorVencido), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    expect(find.byIcon(Icons.history), findsOneWidget);
    expect(find.text('Actualizado el 1 de junio de 2026'), findsOneWidget);

    final Finder botonCambiar = find.byKey(const Key('boton_cambiar_barrio'));
    await tester.ensureVisible(botonCambiar);
    await tester.pumpAndSettle();
    await tester.tap(botonCambiar);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('banner_cache_lista')), findsOneWidget);
    expect(find.text(TextosEs.indicadorIncompleto), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(TextosEs.indicadorNoConfirmado),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.indicadorNoConfirmado), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('campo_busqueda_barrio')),
      -150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('campo_busqueda_barrio')),
      'Barrio Inexistente',
    );
    await tester.pumpAndSettle();

    expect(
      find.text(TextosEs.busquedaSinResultados('Barrio Inexistente')),
      findsOneWidget,
    );
    await tester.tap(find.text(TextosEs.limpiarBusqueda).last);
    await tester.pumpAndSettle();

    expect(find.text('Las Pitas'), findsOneWidget);
    expect(find.text('Daniel Álvarez Burneo'), findsOneWidget);
  });

  testWidgets(
      'muestra BarrioNoVerificable cuando falla catálogo con preferencia previa',
      (WidgetTester tester) async {
    await montarApp(
      tester,
      repo: _RepoSecuencial(<EstadoConsultaBarrio>[
        const ConsultaSinConexionSinDatos(),
      ]),
      prefsIniciales: <String, Object>{
        'ecoruta.barrio_activo.v1':
            '{"barrioId":"san-sebastian","nombreRespaldo":"San Sebastián","seleccionadoEl":"2026-11-20T12:00:00.000Z"}',
      },
    );

    expect(
      find.text(TextosEs.barrioNoVerificable('San Sebastián')),
      findsOneWidget,
    );
    expect(find.text(TextosEs.reintentar), findsOneWidget);
    expect(find.text(TextosEs.cambiarBarrio), findsOneWidget);
  });
}
