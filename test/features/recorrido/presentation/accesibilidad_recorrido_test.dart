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

import '../../../fixtures/barrios_fixture.dart';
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
  @override
  Future<void> borrar() async => guardada = null;
  @override
  Future<void> guardar(PreferenciaBarrioUsuario preferencia) async =>
      guardada = preferencia;
  @override
  Future<PreferenciaBarrioUsuario?> leer() async => guardada;
}

class _FakeHorarioRepo implements HorarioBarriosRepository {
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async =>
      HorarioSinPublicar(barrioId: barrioId);
}

class _FakeRecorridoRepo implements RecorridoOficialRepository {
  @override
  Future<EstadoConsultaRecorrido> consultarPorBarrio({
    required String barrioId,
    required String nombreBarrio,
  }) async {
    return RecorridoPublicadoDisponible(
      publicacion: RecorridoFixture.verificar(
        RecorridoFixture.sanSebastianEnRecorrido,
      ),
      nombreBarrio: nombreBarrio,
    );
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  testWidgets(
      'US4: mantiene legibilidad al 200% en 320x640, áreas táctiles >= 48 dp, SafeArea y liveRegion',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final SemanticsHandle semanticsHandle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            relojProvider.overrideWithValue(
              _RelojFijo(RecorridoFixture.fechaReferenciaUtc),
            ),
            preferenciaBarrioStoreProvider.overrideWithValue(
              _StoreMemoria(
                PreferenciaBarrioUsuario(
                  barrioId: 'san-sebastian',
                  nombreRespaldo: 'San Sebastián',
                  seleccionadoEl: RecorridoFixture.fechaReferenciaUtc,
                ),
              ),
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
            recorridoOficialRepositoryProvider
                .overrideWithValue(_FakeRecorridoRepo()),
          ],
          child: const MaterialApp(
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: <Locale>[Locale('es', 'EC')],
            home: EstadoRecorridoScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(SafeArea), findsAtLeastNWidgets(1));

      // Verificar botones del selector >= 48x48 dp
      for (final Key key in const <Key>[
        Key('boton_modo_estado_real'),
        Key('boton_modo_simulacion_demo'),
        Key('boton_reintentar_recorrido'),
      ]) {
        final Size size = tester.getSize(find.byKey(key));
        expect(size.height, greaterThanOrEqualTo(48.0));
        expect(size.width, greaterThanOrEqualTo(48.0));
      }

      // Cambiar a Simulación (Demo) y verificar controles >= 48 dp y liveRegion
      await tester.tap(find.byKey(const Key('boton_modo_simulacion_demo')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final Finder liveNode = find.byKey(const Key('resumen_live_simulacion'));
      expect(liveNode, findsOneWidget);
      expect(
        tester.getSemantics(liveNode).getSemanticsData().label,
        contains('Simulación'),
      );

      for (final Key key in const <Key>[
        Key('boton_simulacion_principal'),
        Key('boton_simulacion_reiniciar'),
        Key('boton_simulacion_paso_anterior'),
        Key('boton_simulacion_siguiente_paso'),
      ]) {
        final Finder finder = find.byKey(key);
        await tester.ensureVisible(finder);
        final Size size = tester.getSize(finder);
        expect(size.height, greaterThanOrEqualTo(48.0));
        expect(size.width, greaterThanOrEqualTo(48.0));
      }

      expect(find.text(TextosEs.simulacionEtiquetaPersistente), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });
}
