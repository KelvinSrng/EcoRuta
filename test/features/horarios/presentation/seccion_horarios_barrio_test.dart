import 'dart:async';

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
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fixtures/barrios_fixture.dart';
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

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  Future<void> montarApp(
    WidgetTester tester, {
    required HorarioBarriosRepository horarioRepo,
    required DateTime ahoraUtc,
    String barrioId = 'san-sebastian',
    String nombreBarrio = 'San Sebastián',
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1':
          '{"barrioId":"$barrioId","nombreRespaldo":"$nombreBarrio","seleccionadoEl":"2026-11-20T12:00:00.000Z"}',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          relojProvider.overrideWithValue(_RelojFijo(ahoraUtc)),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            _FakeCatalogoRepo(
              ConsultaDisponible(
                barrios: <BarrioConsultado>[
                  BarriosFixture.consultar(
                    BarriosFixture.sanSebastian,
                    ahora: ahoraUtc,
                  ),
                  BarriosFixture.consultar(
                    BarriosFixture.jipiro,
                    ahora: ahoraUtc,
                  ),
                  BarriosFixture.consultar(
                    BarriosFixture.laPraderaSinParroquia,
                    ahora: ahoraUtc,
                  ),
                  BarriosFixture.consultar(
                    BarriosFixture.noConfirmado,
                    ahora: ahoraUtc,
                  ),
                  BarriosFixture.consultar(
                    BarriosFixture.incompleto,
                    ahora: ahoraUtc,
                  ),
                ],
                origen: OrigenDato.servidor,
              ),
            ),
          ),
          horarioBarriosRepositoryProvider.overrideWithValue(horarioRepo),
        ],
        child: const EcoRutaApp(),
      ),
    );
  }

  testWidgets(
      'US1: muestra próxima recolección, funda, estimación referencial y trazabilidad oficial',
      (WidgetTester tester) async {
    await montarApp(
      tester,
      ahoraUtc: HorariosFixture.fechaReferenciaUtc,
      horarioRepo: _FakeHorarioRepo(
        (_) async => HorarioDisponible(
          horario: HorariosFixture.consultar(HorariosFixture.sanSebastian),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('tarjeta_proxima_recoleccion')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('etiqueta_dia_proxima')), findsOneWidget);
    expect(find.text(TextosEs.hoy), findsAtLeastNWidgets(1));
    expect(
        find.text('Funda negra (no aprovechables)'), findsAtLeastNWidgets(1));
    expect(
        find.text('Horario estimado: 07:00 – 09:00'), findsAtLeastNWidgets(1));
    expect(find.text(TextosEs.notaEstimacionReferencial), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('trazabilidad_horarios')),
        matching: find.text(
          TextosEs.fuenteLabel(HorariosFixture.fuenteEjemplo),
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('trazabilidad_horarios')),
        matching: find.text('Actualizado el 15 de noviembre de 2026'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'US2: muestra calendario semanal diferenciado, ventana concluida hoy y limpia al cambiar de barrio',
      (WidgetTester tester) async {
    // Viernes 09:30 Loja = 14:30 UTC (ventana de 07:00-09:00 ya concluyó).
    final DateTime viernesDespues = DateTime.utc(2026, 11, 20, 14, 30);

    await montarApp(
      tester,
      ahoraUtc: viernesDespues,
      horarioRepo: _FakeHorarioRepo((String barrioId) async {
        if (barrioId == 'san-sebastian') {
          return HorarioDisponible(
            horario: HorariosFixture.consultar(
              HorariosFixture.sanSebastian,
              ahoraUtc: viernesDespues,
            ),
          );
        }
        return HorarioSinPublicar(barrioId: barrioId);
      }),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('lista_turnos_semanales')), findsOneWidget);
    expect(find.text('Próximo lunes'), findsOneWidget);
    expect(find.text(TextosEs.ventanaConcluidaHoy), findsOneWidget);
    expect(find.text('Funda verde (orgánicos)'), findsAtLeastNWidgets(1));
    expect(find.text('Funda azul (reciclables)'), findsOneWidget);
    expect(find.text('Funda negra (no aprovechables)'), findsOneWidget);

    // Cambia hacia La Pradera (sin calendario publicado).
    final Finder botonCambiar = find.byKey(const Key('boton_cambiar_barrio'));
    await tester.ensureVisible(botonCambiar);
    await tester.tap(botonCambiar);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('item_barrio_la-pradera')));
    await tester.pumpAndSettle();

    expect(
        find.byKey(const Key('estado_horarios_sin_publicar')), findsOneWidget);
    expect(find.text(TextosEs.horarioSinPublicar), findsOneWidget);
    expect(find.text('Funda azul (reciclables)'), findsNothing);
    expect(find.byKey(const Key('tarjeta_proxima_recoleccion')), findsNothing);
  });

  testWidgets(
      'US3: cubre cargando con liveRegion, sin conexión, error, caché vencida, no confirmado y parcial',
      (WidgetTester tester) async {
    final Completer<EstadoHorarioBarrio> cargaInicial =
        Completer<EstadoHorarioBarrio>();
    int paso = 0;

    await montarApp(
      tester,
      ahoraUtc: HorariosFixture.fechaReferenciaUtc,
      horarioRepo: _FakeHorarioRepo((String barrioId) {
        final int actual = paso++;
        switch (actual) {
          case 0:
            return cargaInicial.future;
          case 1:
            return Future<EstadoHorarioBarrio>.value(
              HorarioError(barrioId: barrioId, tipo: TipoError.tiempoAgotado),
            );
          case 2:
            return Future<EstadoHorarioBarrio>.value(
              HorarioDisponible(
                horario: HorariosFixture.consultar(
                  HorariosFixture.jipiroVencido,
                  origen: OrigenDato.cache,
                ),
              ),
            );
          case 3:
            return Future<EstadoHorarioBarrio>.value(
              HorarioDisponible(
                horario: HorariosFixture.consultar(
                  HorariosFixture.danielAlvarezParcial,
                ),
              ),
            );
          default:
            return Future<EstadoHorarioBarrio>.value(
              HorarioDisponible(
                horario: HorariosFixture.consultar(
                  HorariosFixture.motupeNoConfirmado,
                ),
              ),
            );
        }
      }),
    );

    // Avanza frame inicial: debe mostrar estado cargando con liveRegion.
    await tester.pump();
    await tester.pump();
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(find.byKey(const Key('estado_horarios_cargando')), findsOneWidget);
    final SemanticsNode nodo =
        tester.getSemantics(find.byKey(const Key('estado_horarios_cargando')));
    expect(nodo.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
    handle.dispose();

    // Completa con sin conexión sin datos.
    cargaInicial.complete(
      const HorarioSinConexionSinDatos(barrioId: 'san-sebastian'),
    );
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.horarioSinConexionSinDatos), findsOneWidget);

    // Reintentar -> tiempo agotado.
    final Finder btnSinConexion = find.descendant(
      of: find.byKey(const Key('estado_horarios_sin_conexion')),
      matching: find.text(TextosEs.reintentar),
    );
    await tester.ensureVisible(btnSinConexion);
    await tester.tap(btnSinConexion);
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.horarioErrorTiempoAgotado), findsOneWidget);

    // Reintentar -> caché vencida (>30 días) conservando fecha original.
    final Finder btnError = find.descendant(
      of: find.byKey(const Key('estado_horarios_error')),
      matching: find.text(TextosEs.reintentar),
    );
    await tester.ensureVisible(btnError);
    await tester.tap(btnError);
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.indicadorCache), findsOneWidget);
    expect(find.text(TextosEs.indicadorVencido), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('trazabilidad_horarios')),
        matching: find.text('Actualizado el 1 de octubre de 2026'),
      ),
      findsOneWidget,
    );

    // Reintentar -> horario parcial (sin hora y sin funda).
    final Finder btnCache = find.byKey(const Key('boton_reintentar_horarios'));
    await tester.ensureVisible(btnCache);
    await tester.tap(btnCache);
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.horarioEstimadoNoDisponible),
        findsAtLeastNWidgets(1));
    expect(find.text(TextosEs.fundaPendienteConfirmacion), findsOneWidget);
    expect(find.text(TextosEs.indicadorIncompleto), findsOneWidget);
  });
}
