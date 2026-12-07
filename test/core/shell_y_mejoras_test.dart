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
import 'package:ecoruta_loja/features/guia_residuos/domain/guia_residuos_repository.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:ecoruta_loja/features/recorrido/application/providers.dart';
import 'package:ecoruta_loja/features/recorrido/domain/consulta_estado_recorrido.dart';
import 'package:ecoruta_loja/features/recorrido/domain/recorrido_oficial_repository.dart';
import 'package:ecoruta_loja/features/recordatorios/data/gestor_permiso_notificaciones_nativo.dart';
import 'package:ecoruta_loja/features/recordatorios/data/programador_notificaciones_nativo.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/anticipacion_recordatorio.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/estado_permiso_notificacion.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/programador_notificaciones_locales.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/turno_programable.dart';
import 'package:ecoruta_loja/features/horarios/domain/hora_minuto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/barrios_fixture.dart';
import '../fixtures/guia_residuos_fixture.dart';
import '../fixtures/horarios_fixture.dart';
import '../fixtures/recorrido_fixture.dart';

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
  _FakeHorarioRepo(this.estado);
  final EstadoHorarioBarrio estado;
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async =>
      estado;
}

class _FakeGuiaRepo implements GuiaResiduosRepository {
  _FakeGuiaRepo(this.estado);
  final EstadoGuiaResiduos estado;
  @override
  Future<EstadoGuiaResiduos> consultarGuia() async => estado;
}

class _FakeRecorridoRepo implements RecorridoOficialRepository {
  _FakeRecorridoRepo(this.estado);
  final EstadoConsultaRecorrido estado;
  @override
  Future<EstadoConsultaRecorrido> consultarPorBarrio({
    required String barrioId,
    required String nombreBarrio,
  }) async =>
      estado;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  Future<void> montarApp(
    WidgetTester tester, {
    required Size size,
    Map<String, Object> prefsIniciales = const <String, Object>{},
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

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
            _FakeCatalogoRepo(
              ConsultaDisponible(
                barrios: <BarrioConsultado>[
                  BarriosFixture.consultar(
                    BarriosFixture.sanSebastian,
                    ahora: HorariosFixture.fechaReferenciaUtc,
                  ),
                  BarriosFixture.consultar(
                    BarriosFixture.jipiro,
                    ahora: HorariosFixture.fechaReferenciaUtc,
                  ),
                  BarriosFixture.consultar(
                    BarriosFixture.vencido,
                    ahora: HorariosFixture.fechaReferenciaUtc,
                  ),
                ],
                origen: OrigenDato.servidor,
              ),
            ),
          ),
          horarioBarriosRepositoryProvider.overrideWithValue(
            _FakeHorarioRepo(
              HorarioDisponible(
                horario: HorariosFixture.consultar(
                  HorariosFixture.sanSebastian,
                  ahoraUtc: HorariosFixture.fechaReferenciaUtc,
                ),
              ),
            ),
          ),
          guiaResiduosRepositoryProvider.overrideWithValue(
            _FakeGuiaRepo(
              GuiaDisponible(guia: GuiaResiduosFixture.guiaCompleta()),
            ),
          ),
          recorridoOficialRepositoryProvider.overrideWithValue(
            _FakeRecorridoRepo(
              RecorridoPublicadoDisponible(
                publicacion: RecorridoFixture.verificar(
                  RecorridoFixture.sanSebastianEnRecorrido,
                ),
                nombreBarrio: 'San Sebastián',
              ),
            ),
          ),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
      'ShellPrincipal muestra NavigationBar en móvil y filtra parroquias/guía',
      (WidgetTester tester) async {
    await montarApp(tester, size: const Size(420, 840));

    expect(find.byKey(const Key('barra_navegacion_inferior')), findsOneWidget);
    expect(find.byKey(const Key('barra_navegacion_rail')), findsNothing);

    // Filtros de parroquia (>2 parroquias: El Valle, San Sebastián, Sucre).
    await tester.tap(find.widgetWithText(ChoiceChip, 'El Valle'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('item_barrio_jipiro')), findsOneWidget);
    expect(find.byKey(const Key('item_barrio_san-sebastian')), findsNothing);

    await tester
        .tap(find.widgetWithText(ChoiceChip, TextosEs.todasLasParroquias));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('item_barrio_san-sebastian')),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('item_barrio_san-sebastian')), findsOneWidget);

    // Navega a Guía mediante tab y usa chips de filtro y búsqueda rápida.
    await tester.tap(find.byKey(const Key('nav_tab_guia')));
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.guiaResiduosTitulo), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Funda verde'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tarjeta_guia_funda_verde')), findsOneWidget);
    expect(find.byKey(const Key('tarjeta_guia_funda_azul')), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, TextosEs.filtroGuiaTodas));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'Pilas'));
    await tester.pumpAndSettle();
    expect(find.text('Pilas y baterías usadas'), findsOneWidget);

    // Navega a Recorrido mediante tab.
    await tester.tap(find.byKey(const Key('nav_tab_recorrido')));
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.recorridoTitulo), findsOneWidget);
  });

  testWidgets(
      'ShellPrincipal usa NavigationRail en Web/escritorio y muestra tira semanal, cuenta regresiva y progreso',
      (WidgetTester tester) async {
    await montarApp(
      tester,
      size: const Size(1100, 820),
      prefsIniciales: <String, Object>{
        'ecoruta.barrio_activo.v1':
            '{"barrioId":"san-sebastian","nombreRespaldo":"San Sebastián","seleccionadoEl":"2026-11-20T12:00:00.000Z"}',
      },
    );

    expect(find.byKey(const Key('barra_navegacion_rail')), findsOneWidget);
    expect(find.byKey(const Key('barra_navegacion_inferior')), findsNothing);
    expect(find.byKey(const Key('etiqueta_cuenta_regresiva_proxima')),
        findsOneWidget);
    expect(find.byKey(const Key('tira_semanal_horarios')), findsOneWidget);

    await tester.tap(find.text(TextosEs.tabRecorrido));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('linea_progreso_recorrido')), findsOneWidget);
  });

  test(
      'GestorPermisoNotificacionesWeb y ProgramadorNotificacionesWeb en stub VM',
      () async {
    const GestorPermisoNotificacionesWeb gestor =
        GestorPermisoNotificacionesWeb();
    expect(
      await gestor.consultarEstado(solicitadoPreviamente: false),
      EstadoPermisoNotificacion.noSoportadoPlataforma,
    );
    expect(
      await gestor.solicitarJustInTime(solicitadoPreviamente: false),
      EstadoPermisoNotificacion.noSoportadoPlataforma,
    );
    expect(await gestor.abrirAjustesSistema(), isFalse);

    final ProgramadorNotificacionesWeb programador =
        ProgramadorNotificacionesWeb();
    await expectLater(
      () => programador.programarSemanal(
        turno: TurnoProgramable(
          notificacionId: 1,
          diaSemanaRecoleccion: 1,
          horaInicioEstimada: const HoraMinuto(hora: 7, minuto: 0),
          horaFinEstimada: const HoraMinuto(hora: 9, minuto: 0),
          nombreFunda: 'Funda verde (orgánicos)',
          claveColorFunda: 'verde',
          diaSemanaAviso: 1,
          horaAviso: const HoraMinuto(hora: 6, minuto: 30),
          cruzaMedianoche: false,
          proximoDisparoLoja: DateTime(2026, 11, 23, 6, 30),
        ),
        nombreBarrio: 'San Sebastián',
        anticipacion: AnticipacionRecordatorio.min30,
        datosConAdvertencia: false,
      ),
      throwsA(isA<ExcepcionPlataformaNoSoportada>()),
    );
    expect(await programador.contarPendientes(), 0);
  });
}
