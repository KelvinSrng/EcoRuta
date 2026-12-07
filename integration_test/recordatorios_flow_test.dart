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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/fixtures/barrios_fixture.dart';
import '../test/fixtures/horarios_fixture.dart';
import '../test/fixtures/recordatorios_fixture.dart';

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

class _FlowCatalogoRepo implements CatalogoBarriosRepository {
  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() async => ConsultaDisponible(
        barrios: <BarrioConsultado>[
          BarriosFixture.consultar(BarriosFixture.sanSebastian),
          BarriosFixture.consultar(BarriosFixture.jipiro),
        ],
        origen: OrigenDato.servidor,
      );
}

class _FlowHorarioRepo implements HorarioBarriosRepository {
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async {
    if (barrioId == 'san-sebastian') {
      return HorarioDisponible(
        horario: HorariosFixture.consultar(HorariosFixture.sanSebastian),
      );
    }
    if (barrioId == 'jipiro') {
      return HorarioDisponible(
        horario: HorariosFixture.consultar(
          HorariosFixture.jipiroVencido,
          ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
        ),
      );
    }
    return HorarioSinPublicar(barrioId: barrioId);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  testWidgets(
      'flujo completo: arranque sin permisos, rechazo y alternativa visual, activación, pausa, reconciliación y cancelación',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final FakeProgramadorNotificacionesLocales programador =
        FakeProgramadorNotificacionesLocales();
    final FakeGestorPermisoNotificaciones gestor =
        FakeGestorPermisoNotificaciones(
      estadoActual: EstadoPermisoNotificacion.noSolicitado,
      resultadoAlSolicitar: EstadoPermisoNotificacion.denegado,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          relojProvider.overrideWithValue(
            _RelojFijo(RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc),
          ),
          catalogoBarriosRepositoryProvider
              .overrideWithValue(_FlowCatalogoRepo()),
          horarioBarriosRepositoryProvider
              .overrideWithValue(_FlowHorarioRepo()),
          programadorNotificacionesProvider.overrideWithValue(programador),
          gestorPermisoNotificacionesProvider.overrideWithValue(gestor),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1) Primer arranque: elige San Sebastián sin pedir permiso de notificaciones.
    expect(gestor.solicitudesJustInTime, 0);
    await tester.tap(find.byKey(const Key('item_barrio_san-sebastian')));
    await tester.pumpAndSettle();
    expect(gestor.solicitudesJustInTime, 0);

    // 2) Abre Recordatorios locales desde la tarjeta resumen.
    final Finder botonAbrir =
        find.byKey(const Key('boton_abrir_recordatorios'));
    await tester.scrollUntilVisible(
      botonAbrir,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(botonAbrir);
    await tester.pumpAndSettle();

    // 3) Intenta activar y deniega -> alternativa visual sin alertas activas.
    final Finder botonActivar =
        find.byKey(const Key('boton_activar_recordatorios'));
    await tester.scrollUntilVisible(
      botonActivar,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(botonActivar);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('boton_permiso_continuar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tarjeta_alternativa_visual')), findsOneWidget);
    expect(programador.programadas, isEmpty);

    // 4) Concede permiso en el siguiente intento -> activa 3 alertas.
    gestor.resultadoAlSolicitar = EstadoPermisoNotificacion.concedido;
    final Finder botonReintentarPermiso =
        find.byKey(const Key('boton_reintentar_permiso'));
    await tester.scrollUntilVisible(
      botonReintentarPermiso,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(botonReintentarPermiso);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('boton_permiso_continuar')));
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.recordatoriosActivosTitulo), findsOneWidget);
    expect(programador.programadas, hasLength(3));

    // 5) Pausa y reanuda.
    final Finder botonPausar =
        find.byKey(const Key('boton_pausar_recordatorios'));
    await tester.scrollUntilVisible(
      botonPausar,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(botonPausar);
    await tester.pumpAndSettle();
    expect(programador.programadas, isEmpty);

    await tester.tap(find.byKey(const Key('boton_reanudar_recordatorios')));
    await tester.pumpAndSettle();
    expect(programador.programadas, hasLength(3));

    // 6) Regresa a Tu barrio en Loja y cambia a Jipiro -> reconcilia a Jipiro (2 turnos).
    await tester.pageBack();
    await tester.pumpAndSettle();

    final Finder botonCambiar = find.byKey(const Key('boton_cambiar_barrio'));
    await tester.scrollUntilVisible(
      botonCambiar,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(botonCambiar);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('item_barrio_jipiro')));
    await tester.pumpAndSettle();

    expect(programador.programadas, hasLength(2));
    expect(
      programador.programadas.every(
        (NotificacionProgramadaFake item) => item.nombreBarrio == 'Jipiro',
      ),
      isTrue,
    );

    // 7) Entra a recordatorios de Jipiro y cancela definitivamente.
    final Finder botonAbrirJipiro =
        find.byKey(const Key('boton_abrir_recordatorios'));
    await tester.scrollUntilVisible(
      botonAbrirJipiro,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(botonAbrirJipiro);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('banner_reconciliacion_recordatorios')),
      findsOneWidget,
    );
    final Finder botonCancelar =
        find.byKey(const Key('boton_cancelar_recordatorios'));
    await tester.scrollUntilVisible(
      botonCancelar,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(botonCancelar);
    await tester.pumpAndSettle();

    expect(
        find.text(TextosEs.recordatoriosSinConfigurarTitulo), findsOneWidget);
    expect(programador.programadas, isEmpty);
  });
}
