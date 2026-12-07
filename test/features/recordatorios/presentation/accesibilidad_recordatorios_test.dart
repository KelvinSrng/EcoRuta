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
import 'package:ecoruta_loja/features/recordatorios/application/providers.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/estado_permiso_notificacion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fixtures/barrios_fixture.dart';
import '../../../fixtures/horarios_fixture.dart';
import '../../../fixtures/recordatorios_fixture.dart';

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

class _FakeCatalogoRepo implements CatalogoBarriosRepository {
  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() async => ConsultaDisponible(
        barrios: <BarrioConsultado>[
          BarriosFixture.consultar(BarriosFixture.sanSebastian),
        ],
        origen: OrigenDato.servidor,
      );
}

class _FakeHorarioRepo implements HorarioBarriosRepository {
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async =>
      HorarioDisponible(
        horario: HorariosFixture.consultar(
          HorariosFixture.sanSebastian,
          origen: OrigenDato.cache,
          ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
        ),
      );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  testWidgets(
      'sin desbordes con textScaler 2.0 en 320x640, áreas >= 48 dp y Semantics claros',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1':
          '{"barrioId":"san-sebastian","nombreRespaldo":"San Sebastián","seleccionadoEl":"2026-11-20T11:00:00.000Z"}',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final FakeProgramadorNotificacionesLocales programador =
        FakeProgramadorNotificacionesLocales();
    final FakeGestorPermisoNotificaciones gestor =
        FakeGestorPermisoNotificaciones(
      estadoActual: EstadoPermisoNotificacion.noSolicitado,
      resultadoAlSolicitar: EstadoPermisoNotificacion.concedido,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          relojProvider.overrideWithValue(
            _RelojFijo(RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc),
          ),
          catalogoBarriosRepositoryProvider
              .overrideWithValue(_FakeCatalogoRepo()),
          horarioBarriosRepositoryProvider
              .overrideWithValue(_FakeHorarioRepo()),
          programadorNotificacionesProvider.overrideWithValue(programador),
          gestorPermisoNotificacionesProvider.overrideWithValue(gestor),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Verifica botón de tarjeta resumen en Tu barrio en Loja (>= 48 dp).
    final Finder botonResumen =
        find.byKey(const Key('boton_abrir_recordatorios'));
    await tester.scrollUntilVisible(
      botonResumen,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(botonResumen).height, greaterThanOrEqualTo(48.0));

    await tester.tap(botonResumen);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Verifica opciones de anticipación >= 48 dp.
    for (final int min in <int>[15, 30, 60, 120]) {
      final Finder opcion = find.byKey(Key('opcion_anticipacion_$min'));
      await tester.scrollUntilVisible(
        opcion,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(opcion).height, greaterThanOrEqualTo(48.0));
    }

    // Verifica diálogo just-in-time sin desbordes con texto al 200 %.
    final Finder botonActivar =
        find.byKey(const Key('boton_activar_recordatorios'));
    await tester.scrollUntilVisible(
      botonActivar,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(botonActivar).height, greaterThanOrEqualTo(48.0));

    await tester.tap(botonActivar);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester
          .getSize(find.byKey(const Key('dialogo_permiso_just_in_time')))
          .width,
      lessThanOrEqualTo(320.0),
    );
    final Finder botonContinuar =
        find.byKey(const Key('boton_permiso_continuar'));
    await tester.ensureVisible(botonContinuar);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(botonContinuar).height,
      greaterThanOrEqualTo(48.0),
    );

    await tester.tap(botonContinuar);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Verifica botones reversibles en estado Activos >= 48 dp y Semantics liveRegion.
    expect(find.text(TextosEs.recordatoriosActivosTitulo), findsOneWidget);
    for (final String keyName in <String>[
      'boton_pausar_recordatorios',
      'boton_reprogramar_recordatorios',
      'boton_cancelar_recordatorios',
    ]) {
      final Finder boton = find.byKey(Key(keyName));
      await tester.scrollUntilVisible(
        boton,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(boton).height, greaterThanOrEqualTo(48.0));
    }

    final SemanticsHandle handle = tester.ensureSemantics();
    final SemanticsNode nodoEstado = tester.getSemantics(
      find.byKey(const Key('tarjeta_estado_activos')),
    );
    expect(nodoEstado.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });
}
