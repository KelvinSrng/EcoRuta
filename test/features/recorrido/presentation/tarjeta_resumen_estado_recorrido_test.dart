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
import 'package:ecoruta_loja/features/recorrido/presentation/widgets/tarjeta_resumen_estado_recorrido.dart';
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
  _FakeRecorridoRepo(this.resultado);
  final EstadoConsultaRecorrido resultado;
  @override
  Future<EstadoConsultaRecorrido> consultarPorBarrio({
    required String barrioId,
    required String nombreBarrio,
  }) async =>
      resultado;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  Widget envolver({
    required EstadoConsultaRecorrido resultado,
    PreferenciaBarrioUsuario? pref,
    VoidCallback? onTap,
  }) {
    return ProviderScope(
      overrides: <Override>[
        relojProvider.overrideWithValue(
          _RelojFijo(RecorridoFixture.fechaReferenciaUtc),
        ),
        preferenciaBarrioStoreProvider.overrideWithValue(_StoreMemoria(pref)),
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
        horarioBarriosRepositoryProvider.overrideWithValue(_FakeHorarioRepo()),
        recorridoOficialRepositoryProvider.overrideWithValue(
          _FakeRecorridoRepo(resultado),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const <Locale>[Locale('es', 'EC')],
        home: Scaffold(
          body: TarjetaResumenEstadoRecorrido(
            onAbrirRecorrido: onTap ?? () {},
          ),
        ),
      ),
    );
  }

  testWidgets('muestra estado confirmado oficial y navega al tocar',
      (WidgetTester tester) async {
    bool abrio = false;
    await tester.pumpWidget(
      envolver(
        pref: PreferenciaBarrioUsuario(
          barrioId: 'san-sebastian',
          nombreRespaldo: 'San Sebastián',
          seleccionadoEl: RecorridoFixture.fechaReferenciaUtc,
        ),
        resultado: RecorridoPublicadoDisponible(
          publicacion: RecorridoFixture.verificar(
            RecorridoFixture.sanSebastianEnRecorrido,
          ),
          nombreBarrio: 'San Sebastián',
        ),
        onTap: () => abrio = true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.tarjetaResumenRecorridoTitulo), findsOneWidget);
    expect(find.text(TextosEs.estadoEnRecorrido), findsOneWidget);
    expect(find.text(TextosEs.indicadorVigente), findsOneWidget);
    expect(find.text(TextosEs.simulacionEtiquetaPersistente), findsNothing);

    await tester.tap(find.byKey(const Key('boton_abrir_estado_recorrido')));
    expect(abrio, isTrue);
  });

  testWidgets('muestra Sin barrio activo cuando no hay selección',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      envolver(
        pref: null,
        resultado: const RecorridoSinBarrioActivo(
          motivo: MotivoSinBarrioRecorrido.sinSeleccion,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.recorridoSinBarrioTitulo), findsOneWidget);
    expect(find.text(TextosEs.abrirRecorridoSinBarrio), findsOneWidget);
  });

  testWidgets(
      'muestra Sin seguimiento en tiempo real publicado con caché si consta',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      envolver(
        pref: PreferenciaBarrioUsuario(
          barrioId: 'san-sebastian',
          nombreRespaldo: 'San Sebastián',
          seleccionadoEl: RecorridoFixture.fechaReferenciaUtc,
        ),
        resultado: const RecorridoSinSeguimientoPublicado(
          barrioId: 'san-sebastian',
          nombreBarrio: 'San Sebastián',
          origenPublicacion: OrigenDato.cache,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.recorridoSinSeguimientoTitulo), findsOneWidget);
    expect(find.textContaining(TextosEs.indicadorCache), findsOneWidget);
  });

  testWidgets('muestra advertencia combinada de caché y vencimiento si aplica',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      envolver(
        pref: PreferenciaBarrioUsuario(
          barrioId: 'san-sebastian',
          nombreRespaldo: 'San Sebastián',
          seleccionadoEl: RecorridoFixture.fechaReferenciaUtc,
        ),
        resultado: RecorridoPublicadoDisponible(
          publicacion: RecorridoFixture.verificar(
            RecorridoFixture.jipiroVencido,
            origen: OrigenDato.cache,
          ),
          nombreBarrio: 'Jipiro',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('${TextosEs.indicadorCache}, ${TextosEs.indicadorVencido}'),
      findsOneWidget,
    );
  });
}
