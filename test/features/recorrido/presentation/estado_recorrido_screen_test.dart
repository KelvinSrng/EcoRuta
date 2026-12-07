import 'dart:async';

import 'package:ecoruta_loja/app.dart';
import 'package:ecoruta_loja/core/fecha/formato_fecha.dart';
import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/barrios/domain/preferencia_barrio_store.dart';
import 'package:ecoruta_loja/features/barrios/domain/preferencia_barrio_usuario.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:ecoruta_loja/features/recorrido/application/providers.dart';
import 'package:ecoruta_loja/features/recorrido/domain/consulta_estado_recorrido.dart';
import 'package:ecoruta_loja/features/recorrido/domain/recorrido_oficial_repository.dart';
import 'package:ecoruta_loja/features/recorrido/presentation/estado_recorrido_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fixtures/barrios_fixture.dart';
import '../../../fixtures/horarios_fixture.dart';
import '../../../fixtures/recorrido_fixture.dart';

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

class _StoreMemoria implements PreferenciaBarrioStore {
  _StoreMemoria([this.guardada]);
  PreferenciaBarrioUsuario? guardada;
  int escrituras = 0;

  @override
  Future<void> borrar() async {
    escrituras++;
    guardada = null;
  }

  @override
  Future<void> guardar(PreferenciaBarrioUsuario preferencia) async {
    escrituras++;
    guardada = preferencia;
  }

  @override
  Future<PreferenciaBarrioUsuario?> leer() async => guardada;
}

class _FakeHorarioRepo implements HorarioBarriosRepository {
  _FakeHorarioRepo([this.handler]);
  final Future<EstadoHorarioBarrio> Function(String barrioId)? handler;
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async {
    if (handler != null) {
      return handler!(barrioId);
    }
    return HorarioSinPublicar(barrioId: barrioId);
  }
}

class _FakeRecorridoRepo implements RecorridoOficialRepository {
  _FakeRecorridoRepo(this.handler);
  final Future<EstadoConsultaRecorrido> Function(
    String barrioId,
    String nombreBarrio,
  ) handler;

  @override
  Future<EstadoConsultaRecorrido> consultarPorBarrio({
    required String barrioId,
    required String nombreBarrio,
  }) =>
      handler(barrioId, nombreBarrio);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  Widget construirPantalla({
    required _FakeRecorridoRepo recorridoRepo,
    _FakeHorarioRepo? horarioRepo,
    _StoreMemoria? store,
    EstadoConsultaBarrio? catalogo,
  }) {
    final _StoreMemoria storeFinal = store ??
        _StoreMemoria(
          PreferenciaBarrioUsuario(
            barrioId: 'san-sebastian',
            nombreRespaldo: 'San Sebastián',
            seleccionadoEl: RecorridoFixture.fechaReferenciaUtc,
          ),
        );
    final EstadoConsultaBarrio catalogoFinal = catalogo ??
        ConsultaDisponible(
          barrios: <BarrioConsultado>[
            BarriosFixture.consultar(BarriosFixture.sanSebastian),
            BarriosFixture.consultar(BarriosFixture.jipiro),
          ],
          origen: OrigenDato.servidor,
        );

    return ProviderScope(
      key: UniqueKey(),
      overrides: <Override>[
        relojProvider.overrideWithValue(
          _RelojFijo(RecorridoFixture.fechaReferenciaUtc),
        ),
        preferenciaBarrioStoreProvider.overrideWithValue(storeFinal),
        catalogoBarriosRepositoryProvider
            .overrideWithValue(_FakeCatalogoRepo(catalogoFinal)),
        horarioBarriosRepositoryProvider
            .overrideWithValue(horarioRepo ?? _FakeHorarioRepo()),
        recorridoOficialRepositoryProvider.overrideWithValue(recorridoRepo),
      ],
      child: const MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: <Locale>[Locale('es', 'EC')],
        home: EstadoRecorridoScreen(),
      ),
    );
  }

  testWidgets(
      'US1: muestra estado oficial vigente, estimación referencial, fuente y hora ECT',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      construirPantalla(
        recorridoRepo: _FakeRecorridoRepo((String _, String nombre) async {
          return RecorridoPublicadoDisponible(
            publicacion: RecorridoFixture.verificar(
              RecorridoFixture.sanSebastianEnRecorrido,
            ),
            nombreBarrio: nombre,
          );
        }),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('San Sebastián'), findsOneWidget);
    expect(find.text(TextosEs.indicadorVigente), findsOneWidget);
    expect(find.text(TextosEs.estadoEnRecorrido), findsOneWidget);
    expect(
      find.text(
          TextosEs.tramoPublicadoLabel('Av. Universitaria y 10 de Agosto')),
      findsOneWidget,
    );
    expect(find.text('Funda verde (orgánicos)'), findsOneWidget);
    expect(find.text(TextosEs.notaEstimacionRecorrido), findsOneWidget);
    expect(
      find.text(TextosEs.fuenteLabel(RecorridoFixture.fuenteEjemplo)),
      findsOneWidget,
    );
    expect(
      find.text(
        TextosEs.actualizadoLabel(
          formatearFechaHoraLojaEs(
            RecorridoFixture.sanSebastianEnRecorrido.actualizadoEl!,
          ),
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(TextosEs.simulacionEtiquetaPersistente), findsNothing);
  });

  testWidgets(
      'US2: cubre cargando, caché+vencido, sin conexión, incompleto, no confirmado, error y sin seguimiento',
      (WidgetTester tester) async {
    // 1. Cargando
    final Completer<EstadoConsultaRecorrido> pendiente =
        Completer<EstadoConsultaRecorrido>();
    await tester.pumpWidget(
      construirPantalla(
        recorridoRepo: _FakeRecorridoRepo((_, __) => pendiente.future),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('estado_recorrido_cargando')), findsOneWidget);
    expect(find.text(TextosEs.recorridoCargando), findsOneWidget);
    pendiente.complete(
      const RecorridoSinSeguimientoPublicado(
        barrioId: 'san-sebastian',
        nombreBarrio: 'San Sebastián',
      ),
    );
    await tester.pump();

    // 2. Caché offline + vencido (> 2 h) preservando timestamp original
    await tester.pumpWidget(
      construirPantalla(
        recorridoRepo: _FakeRecorridoRepo((String _, String nombre) async {
          return RecorridoPublicadoDisponible(
            publicacion: RecorridoFixture.verificar(
              RecorridoFixture.jipiroVencido,
              origen: OrigenDato.cache,
            ),
            nombreBarrio: nombre,
          );
        }),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.indicadorCache), findsOneWidget);
    expect(find.text(TextosEs.indicadorVencido), findsOneWidget);
    expect(
      find.text(
        TextosEs.actualizadoLabel(
          formatearFechaHoraLojaEs(
              RecorridoFixture.jipiroVencido.actualizadoEl!),
        ),
      ),
      findsOneWidget,
    );

    // 3. Sin conexión y sin caché
    await tester.pumpWidget(
      construirPantalla(
        recorridoRepo: _FakeRecorridoRepo(
          (String id, String _) async =>
              RecorridoSinConexionSinDatos(barrioId: id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('estado_recorrido_sin_conexion')), findsOneWidget);

    // 4. Incompleto (sin inventar fuente ni hora)
    await tester.pumpWidget(
      construirPantalla(
        recorridoRepo: _FakeRecorridoRepo((String _, String nombre) async {
          return RecorridoPublicadoDisponible(
            publicacion: RecorridoFixture.verificar(
              RecorridoFixture.danielAlvarezIncompleto,
            ),
            nombreBarrio: nombre,
          );
        }),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.indicadorIncompleto), findsOneWidget);
    expect(find.text(TextosEs.estadoOperativoNoConfirmado), findsOneWidget);
    expect(find.byKey(const Key('texto_fuente_recorrido')), findsNothing);
    expect(find.byKey(const Key('texto_actualizado_recorrido')), findsNothing);

    // 5. Pendiente de confirmación municipal
    await tester.pumpWidget(
      construirPantalla(
        recorridoRepo: _FakeRecorridoRepo((String _, String nombre) async {
          return RecorridoPublicadoDisponible(
            publicacion: RecorridoFixture.verificar(
              RecorridoFixture.motupeNoConfirmado,
            ),
            nombreBarrio: nombre,
          );
        }),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.indicadorNoConfirmado), findsOneWidget);
    expect(find.text(TextosEs.estadoOperativoNoConfirmado), findsOneWidget);

    // 6. Error / tiempo agotado
    await tester.pumpWidget(
      construirPantalla(
        recorridoRepo: _FakeRecorridoRepo(
          (String id, String _) async => RecorridoError(
            barrioId: id,
            mensajeServicioAgotado: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('estado_recorrido_error')), findsOneWidget);
    expect(find.text(TextosEs.recorridoErrorTiempoAgotado), findsOneWidget);

    // 7. Sin seguimiento en vivo publicado + 002 NO confirmado (regla E1: nunca mostrar turnos no confirmados como confirmados)
    await tester.pumpWidget(
      construirPantalla(
        horarioRepo: _FakeHorarioRepo((String _) async {
          return HorarioDisponible(
            horario: HorariosFixture.consultar(
              HorariosFixture.motupeNoConfirmado,
            ),
          );
        }),
        recorridoRepo: _FakeRecorridoRepo((String id, String nombre) async {
          return RecorridoSinSeguimientoPublicado(
            barrioId: id,
            nombreBarrio: nombre,
          );
        }),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('estado_recorrido_sin_seguimiento')),
      findsOneWidget,
    );
    expect(find.text(TextosEs.recorridoSinSeguimientoTitulo), findsOneWidget);
    expect(find.text(TextosEs.fundaApoyoNoConfirmadaAviso), findsOneWidget);
    expect(find.text('Funda negra (rechazo)'), findsNothing);
  });

  testWidgets(
      'US2: acceso desde SeleccionBarrioScreen sin barrio activo y apertura de Demo',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          relojProvider.overrideWithValue(
            _RelojFijo(RecorridoFixture.fechaReferenciaUtc),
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
          horarioBarriosRepositoryProvider
              .overrideWithValue(_FakeHorarioRepo()),
          recorridoOficialRepositoryProvider.overrideWithValue(
            _FakeRecorridoRepo(
              (String id, String nombre) async =>
                  RecorridoSinSeguimientoPublicado(
                barrioId: id,
                nombreBarrio: nombre,
              ),
            ),
          ),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle();

    final Finder btnAcceso =
        find.byKey(const Key('boton_abrir_recorrido_sin_barrio'));
    expect(btnAcceso, findsOneWidget);
    await tester.tap(btnAcceso);
    await tester.pumpAndSettle();

    expect(
        find.byKey(const Key('estado_recorrido_sin_barrio')), findsOneWidget);
    await tester.tap(find.text(TextosEs.abrirSimulacionDemo));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('banner_persistente_simulacion')),
      findsOneWidget,
    );
    expect(find.text(TextosEs.simulacionEtiquetaPersistente), findsOneWidget);
  });

  testWidgets(
      'US3: simulación paso a paso funciona aislada (iniciar, pausar, reanudar, reiniciar) sin mutar estado real ni preferencias',
      (WidgetTester tester) async {
    final _StoreMemoria store = _StoreMemoria(null);

    await tester.pumpWidget(
      construirPantalla(
        store: store,
        recorridoRepo: _FakeRecorridoRepo((String id, String nombre) async {
          return RecorridoSinSeguimientoPublicado(
            barrioId: id,
            nombreBarrio: nombre,
          );
        }),
      ),
    );
    await tester.pumpAndSettle();

    // Sin barrio activo en Estado real, cambia a Simulación (Demo)
    expect(
        find.byKey(const Key('estado_recorrido_sin_barrio')), findsOneWidget);
    await tester.tap(find.byKey(const Key('boton_modo_simulacion_demo')));
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.simulacionEtiquetaPersistente), findsOneWidget);
    expect(find.text(TextosEs.simulacionAvisoAislamiento), findsOneWidget);
    expect(find.text(TextosEs.simulacionEstadoListo), findsOneWidget);
    expect(find.text('Dato de ejemplo · Paso 1 de 5'), findsOneWidget);

    // Iniciar simulación y observar avance automático a paso 2 tras 3 s
    final Finder btnPrincipal =
        find.byKey(const Key('boton_simulacion_principal'));
    await tester.ensureVisible(btnPrincipal);
    await tester.tap(btnPrincipal);
    await tester.pump();
    expect(find.text(TextosEs.simulacionEstadoEnCurso), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Dato de ejemplo · Paso 2 de 5'), findsOneWidget);

    // Pausar y verificar que tras 6 s no avanza
    await tester.ensureVisible(btnPrincipal);
    await tester.tap(btnPrincipal);
    await tester.pump();
    expect(find.text(TextosEs.simulacionEstadoPausada), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Dato de ejemplo · Paso 2 de 5'), findsOneWidget);

    // Reanudar -> paso 3 tras 3 s
    await tester.ensureVisible(btnPrincipal);
    await tester.tap(btnPrincipal);
    await tester.pump();
    expect(find.text(TextosEs.simulacionEstadoEnCurso), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Dato de ejemplo · Paso 3 de 5'), findsOneWidget);

    // Reiniciar limpiamente en mitad de secuencia
    final Finder btnReiniciar =
        find.byKey(const Key('boton_simulacion_reiniciar'));
    await tester.ensureVisible(btnReiniciar);
    await tester.tap(btnReiniciar);
    await tester.pump();
    expect(find.text(TextosEs.simulacionEstadoListo), findsOneWidget);
    expect(find.text('Dato de ejemplo · Paso 1 de 5'), findsOneWidget);

    // Avance manual paso a paso
    final Finder btnSiguiente =
        find.byKey(const Key('boton_simulacion_siguiente_paso'));
    await tester.ensureVisible(btnSiguiente);
    await tester.tap(btnSiguiente);
    await tester.pump();
    expect(find.text('Dato de ejemplo · Paso 2 de 5'), findsOneWidget);

    // Volver a Estado real: mantiene el estado real honesto y cero escrituras en 001
    final Finder btnReal = find.byKey(const Key('boton_modo_estado_real'));
    await tester.ensureVisible(btnReal);
    await tester.tap(btnReal);
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('estado_recorrido_sin_barrio')), findsOneWidget);
    expect(store.escrituras, 0);
  });
}
