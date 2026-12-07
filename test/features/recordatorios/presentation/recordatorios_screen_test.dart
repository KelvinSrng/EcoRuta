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
import 'package:ecoruta_loja/features/recordatorios/domain/programador_notificaciones_locales.dart';
import 'package:ecoruta_loja/features/recordatorios/presentation/recordatorios_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
  _FakeCatalogoRepo(this.estado);
  final EstadoConsultaBarrio estado;
  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() async => estado;
}

class _FakeHorarioRepo implements HorarioBarriosRepository {
  _FakeHorarioRepo(this.porBarrio);
  final Map<String, EstadoHorarioBarrio> porBarrio;
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async =>
      porBarrio[barrioId] ?? HorarioSinPublicar(barrioId: barrioId);
}

Widget _envolverPantalla({
  required SharedPreferences prefs,
  required FakeProgramadorNotificacionesLocales programador,
  required FakeGestorPermisoNotificaciones gestorPermiso,
  EstadoConsultaBarrio? catalogo,
  Map<String, EstadoHorarioBarrio>? horarios,
}) {
  return ProviderScope(
    key: UniqueKey(),
    overrides: <Override>[
      sharedPreferencesProvider.overrideWithValue(prefs),
      relojProvider.overrideWithValue(
        _RelojFijo(RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc),
      ),
      catalogoBarriosRepositoryProvider.overrideWithValue(
        _FakeCatalogoRepo(
          catalogo ??
              ConsultaDisponible(
                barrios: <BarrioConsultado>[
                  BarriosFixture.consultar(BarriosFixture.sanSebastian),
                  BarriosFixture.consultar(BarriosFixture.jipiro),
                  BarriosFixture.consultar(BarriosFixture.noConfirmado),
                  BarriosFixture.consultar(BarriosFixture.incompleto),
                ],
                origen: OrigenDato.servidor,
              ),
        ),
      ),
      horarioBarriosRepositoryProvider.overrideWithValue(
        _FakeHorarioRepo(
          horarios ??
              <String, EstadoHorarioBarrio>{
                'san-sebastian': HorarioDisponible(
                  horario:
                      HorariosFixture.consultar(HorariosFixture.sanSebastian),
                ),
                'jipiro': HorarioDisponible(
                  horario: HorariosFixture.consultar(
                    HorariosFixture.jipiroVencido,
                    origen: OrigenDato.cache,
                    ahoraUtc:
                        RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
                  ),
                ),
                'motupe-norte': HorarioDisponible(
                  horario: HorariosFixture.consultar(
                    HorariosFixture.motupeNoConfirmado,
                  ),
                ),
              },
        ),
      ),
      programadorNotificacionesProvider.overrideWithValue(programador),
      gestorPermisoNotificacionesProvider.overrideWithValue(gestorPermiso),
    ],
    child: MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const <Locale>[Locale('es', 'EC')],
      home: const RecordatoriosScreen(),
      onGenerateRoute: (RouteSettings settings) {
        if (settings.name == EcoRutaApp.rutaSeleccionBarrio) {
          return MaterialPageRoute<void>(
            builder: (_) => const Scaffold(
              body: Text(TextosEs.seleccionTitulo),
            ),
          );
        }
        return null;
      },
    ),
  );
}

Future<void> _desplazarYTocar(WidgetTester tester, Key key) async {
  final Finder finder = find.byKey(key);
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  const String prefSanSebastian =
      '{"barrioId":"san-sebastian","nombreRespaldo":"San Sebastián","seleccionadoEl":"2026-11-20T11:00:00.000Z"}';

  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  testWidgets(
      'US1: navega desde Tu barrio en Loja, elige anticipación y activa recordatorios',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1': prefSanSebastian,
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final FakeProgramadorNotificacionesLocales programador =
        FakeProgramadorNotificacionesLocales();
    final FakeGestorPermisoNotificaciones gestor =
        FakeGestorPermisoNotificaciones(
      estadoActual: EstadoPermisoNotificacion.concedido,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          relojProvider.overrideWithValue(
            _RelojFijo(RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc),
          ),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            _FakeCatalogoRepo(
              ConsultaDisponible(
                barrios: <BarrioConsultado>[
                  BarriosFixture.consultar(BarriosFixture.sanSebastian),
                ],
                origen: OrigenDato.servidor,
              ),
            ),
          ),
          horarioBarriosRepositoryProvider.overrideWithValue(
            _FakeHorarioRepo(<String, EstadoHorarioBarrio>{
              'san-sebastian': HorarioDisponible(
                horario:
                    HorariosFixture.consultar(HorariosFixture.sanSebastian),
              ),
            }),
          ),
          programadorNotificacionesProvider.overrideWithValue(programador),
          gestorPermisoNotificacionesProvider.overrideWithValue(gestor),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await _desplazarYTocar(tester, const Key('boton_abrir_recordatorios'));

    expect(find.text(TextosEs.recordatoriosTitulo), findsOneWidget);
    expect(
        find.text(TextosEs.recordatoriosSinConfigurarTitulo), findsOneWidget);
    expect(find.text(TextosEs.recordatoriosNotaEstimacion), findsOneWidget);

    await _desplazarYTocar(tester, const Key('opcion_anticipacion_60'));
    await _desplazarYTocar(tester, const Key('boton_activar_recordatorios'));

    expect(find.text(TextosEs.recordatoriosActivosTitulo), findsOneWidget);
    expect(programador.programadas, hasLength(3));
    expect(find.textContaining('Funda verde'), findsWidgets);
  });

  testWidgets(
      'US2: muestra diálogo just-in-time, alternativa visual ante denegación y detecta revocación en resumed',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1': prefSanSebastian,
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final FakeProgramadorNotificacionesLocales programador =
        FakeProgramadorNotificacionesLocales();
    final FakeGestorPermisoNotificaciones gestor =
        FakeGestorPermisoNotificaciones(
      estadoActual: EstadoPermisoNotificacion.noSolicitado,
      resultadoAlSolicitar: EstadoPermisoNotificacion.denegadoPermanentemente,
    );

    await tester.pumpWidget(
      _envolverPantalla(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
      ),
    );
    await tester.pumpAndSettle();

    expect(gestor.solicitudesJustInTime, 0);

    // Toca activar y elige "Ahora no" -> 0 solicitudes del SO.
    await _desplazarYTocar(tester, const Key('boton_activar_recordatorios'));
    expect(
        find.byKey(const Key('dialogo_permiso_just_in_time')), findsOneWidget);
    await tester.tap(find.byKey(const Key('boton_permiso_ahora_no')));
    await tester.pumpAndSettle();
    expect(gestor.solicitudesJustInTime, 0);

    // Vuelve a tocar activar y elige "Continuar", luego usuario deniega permanentemente.
    await _desplazarYTocar(tester, const Key('boton_activar_recordatorios'));
    await tester.tap(find.byKey(const Key('boton_permiso_continuar')));
    await tester.pumpAndSettle();

    expect(gestor.solicitudesJustInTime, 1);
    expect(programador.programadas, isEmpty);
    expect(
      find.byKey(const Key('tarjeta_estado_permiso_denegado')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('tarjeta_alternativa_visual')), findsOneWidget);
    expect(find.text(TextosEs.recordatoriosActivosTitulo), findsNothing);
    expect(
      find.byKey(const Key('boton_abrir_ajustes_sistema')),
      findsOneWidget,
    );

    // Simula habilitación en ajustes y regreso a primer plano (resumed).
    gestor.estadoAlVolverDeAjustes = EstadoPermisoNotificacion.concedido;
    await _desplazarYTocar(tester, const Key('boton_abrir_ajustes_sistema'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(
        find.text(TextosEs.recordatoriosSinConfigurarTitulo), findsOneWidget);
  });

  testWidgets(
      'US3: pausa, reanuda, reprograma y cancela definitivamente en la UI',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1': prefSanSebastian,
      'ecoruta.recordatorios_locales.v1':
          '{"estado":"activo","minutosAnticipacion":30,"barrioIdVinculado":"san-sebastian","actualizadoEl":"2026-11-20T11:00:00.000Z","permisoSolicitadoPreviamente":true}',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final FakeProgramadorNotificacionesLocales programador =
        FakeProgramadorNotificacionesLocales();
    final FakeGestorPermisoNotificaciones gestor =
        FakeGestorPermisoNotificaciones(
      estadoActual: EstadoPermisoNotificacion.concedido,
    );

    await tester.pumpWidget(
      _envolverPantalla(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.recordatoriosActivosTitulo), findsOneWidget);
    expect(programador.programadas, hasLength(3));

    // Pausa.
    await _desplazarYTocar(tester, const Key('boton_pausar_recordatorios'));
    expect(find.text(TextosEs.recordatoriosPausadosTitulo), findsOneWidget);
    expect(programador.programadas, isEmpty);

    // Reanuda.
    await _desplazarYTocar(tester, const Key('boton_reanudar_recordatorios'));
    expect(find.text(TextosEs.recordatoriosActivosTitulo), findsOneWidget);
    expect(programador.programadas, hasLength(3));

    // Reprograma.
    await _desplazarYTocar(
        tester, const Key('boton_reprogramar_recordatorios'));
    expect(find.text(TextosEs.recordatoriosActivosTitulo), findsOneWidget);

    // Cancela definitivamente.
    await _desplazarYTocar(tester, const Key('boton_cancelar_recordatorios'));
    expect(
        find.text(TextosEs.recordatoriosSinConfigurarTitulo), findsOneWidget);
    expect(programador.programadas, isEmpty);
  });

  testWidgets(
      'US4: cubre sin barrio activo, sin horarios programables, caché/vencidos y error del dispositivo',
      (WidgetTester tester) async {
    // 1) Sin barrio activo.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefsSinBarrio =
        await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _envolverPantalla(
        prefs: prefsSinBarrio,
        programador: FakeProgramadorNotificacionesLocales(),
        gestorPermiso: FakeGestorPermisoNotificaciones(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('estado_recordatorios_sin_barrio')),
        findsOneWidget);

    // 2) Barrio sin horarios programables (no confirmado).
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1':
          '{"barrioId":"motupe-norte","nombreRespaldo":"Motupe Sector Norte","seleccionadoEl":"2026-11-20T11:00:00.000Z"}',
    });
    final SharedPreferences prefsNoConf = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _envolverPantalla(
        prefs: prefsNoConf,
        programador: FakeProgramadorNotificacionesLocales(),
        gestorPermiso: FakeGestorPermisoNotificaciones(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('estado_recordatorios_sin_horarios')),
      findsOneWidget,
    );

    // 3) Datos en caché y vencidos (>30 días) al consultar y activar.
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1':
          '{"barrioId":"jipiro","nombreRespaldo":"Jipiro","seleccionadoEl":"2026-11-20T11:00:00.000Z"}',
    });
    final SharedPreferences prefsCacheVencido =
        await SharedPreferences.getInstance();
    final FakeProgramadorNotificacionesLocales programadorCache =
        FakeProgramadorNotificacionesLocales();
    await tester.pumpWidget(
      _envolverPantalla(
        prefs: prefsCacheVencido,
        programador: programadorCache,
        gestorPermiso: FakeGestorPermisoNotificaciones(
          estadoActual: EstadoPermisoNotificacion.concedido,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('banner_advertencia_datos_recordatorios')),
      findsOneWidget,
    );
    expect(find.text(TextosEs.indicadorCache), findsOneWidget);
    expect(find.text(TextosEs.indicadorVencido), findsOneWidget);

    await _desplazarYTocar(tester, const Key('boton_activar_recordatorios'));
    expect(find.text(TextosEs.recordatoriosActivosTitulo), findsOneWidget);
    expect(programadorCache.programadas, hasLength(2));

    // 4) Error real del dispositivo al programar.
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1': prefSanSebastian,
    });
    final SharedPreferences prefsError = await SharedPreferences.getInstance();
    final FakeProgramadorNotificacionesLocales programadorError =
        FakeProgramadorNotificacionesLocales()
          ..errorAlProgramar = const ExcepcionProgramacionLocal('Fallo nativo');
    await tester.pumpWidget(
      _envolverPantalla(
        prefs: prefsError,
        programador: programadorError,
        gestorPermiso: FakeGestorPermisoNotificaciones(
          estadoActual: EstadoPermisoNotificacion.concedido,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _desplazarYTocar(tester, const Key('boton_activar_recordatorios'));
    expect(
      find.byKey(const Key('estado_recordatorios_error_dispositivo')),
      findsOneWidget,
    );
    expect(find.text(TextosEs.recordatoriosActivosTitulo), findsNothing);
  });
}
