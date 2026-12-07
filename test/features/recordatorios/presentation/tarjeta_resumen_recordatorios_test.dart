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
import 'package:ecoruta_loja/features/recordatorios/presentation/widgets/tarjeta_resumen_recordatorios.dart';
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
  _FakeHorarioRepo(this.estado);
  final EstadoHorarioBarrio estado;
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async =>
      estado;
}

Widget _tarjeta({
  required SharedPreferences prefs,
  required FakeProgramadorNotificacionesLocales programador,
  required FakeGestorPermisoNotificaciones gestor,
  EstadoConsultaBarrio? catalogo,
  EstadoHorarioBarrio? horario,
  VoidCallback? onAbrir,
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
                ],
                origen: OrigenDato.servidor,
              ),
        ),
      ),
      horarioBarriosRepositoryProvider.overrideWithValue(
        _FakeHorarioRepo(
          horario ??
              HorarioDisponible(
                horario:
                    HorariosFixture.consultar(HorariosFixture.sanSebastian),
              ),
        ),
      ),
      programadorNotificacionesProvider.overrideWithValue(programador),
      gestorPermisoNotificacionesProvider.overrideWithValue(gestor),
    ],
    child: MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const <Locale>[Locale('es', 'EC')],
      home: Scaffold(
        body: TarjetaResumenRecordatorios(
          onAbrirRecordatorios: onAbrir ?? () {},
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_EC');
  });

  testWidgets('muestra Sin configurar y permite abrir detalle',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1':
          '{"barrioId":"san-sebastian","nombreRespaldo":"San Sebastián","seleccionadoEl":"2026-11-20T11:00:00.000Z"}',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    bool navego = false;

    await tester.pumpWidget(
      _tarjeta(
        prefs: prefs,
        programador: FakeProgramadorNotificacionesLocales(),
        gestor: FakeGestorPermisoNotificaciones(),
        onAbrir: () => navego = true,
      ),
    );
    await tester.pumpAndSettle();

    expect(
        find.text(TextosEs.recordatoriosSinConfigurarTitulo), findsOneWidget);
    await tester.tap(find.byKey(const Key('boton_abrir_recordatorios')));
    await tester.pumpAndSettle();
    expect(navego, isTrue);
  });

  testWidgets('muestra Activos, Pausados, Permiso denegado, Sin barrio y Error',
      (WidgetTester tester) async {
    // Activos con caché/vencido.
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1':
          '{"barrioId":"jipiro","nombreRespaldo":"Jipiro","seleccionadoEl":"2026-11-20T11:00:00.000Z"}',
      'ecoruta.recordatorios_locales.v1':
          '{"estado":"activo","minutosAnticipacion":30,"barrioIdVinculado":"jipiro","actualizadoEl":"2026-11-20T11:00:00.000Z","permisoSolicitadoPreviamente":true}',
    });
    final SharedPreferences prefsActivos =
        await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _tarjeta(
        prefs: prefsActivos,
        programador: FakeProgramadorNotificacionesLocales(),
        gestor: FakeGestorPermisoNotificaciones(
          estadoActual: EstadoPermisoNotificacion.concedido,
        ),
        horario: HorarioDisponible(
          horario: HorariosFixture.consultar(
            HorariosFixture.jipiroVencido,
            origen: OrigenDato.cache,
            ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining(TextosEs.recordatoriosActivosTitulo),
        findsOneWidget);
    expect(find.textContaining(TextosEs.indicadorCache), findsOneWidget);

    // Pausados.
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1':
          '{"barrioId":"san-sebastian","nombreRespaldo":"San Sebastián","seleccionadoEl":"2026-11-20T11:00:00.000Z"}',
      'ecoruta.recordatorios_locales.v1':
          '{"estado":"pausado","minutosAnticipacion":60,"barrioIdVinculado":"san-sebastian","actualizadoEl":"2026-11-20T11:00:00.000Z","permisoSolicitadoPreviamente":true}',
    });
    final SharedPreferences prefsPausados =
        await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _tarjeta(
        prefs: prefsPausados,
        programador: FakeProgramadorNotificacionesLocales(),
        gestor: FakeGestorPermisoNotificaciones(
          estadoActual: EstadoPermisoNotificacion.concedido,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.recordatoriosPausadosTitulo), findsOneWidget);

    // Permiso no concedido.
    await tester.pumpWidget(
      _tarjeta(
        prefs: prefsActivos,
        programador: FakeProgramadorNotificacionesLocales(),
        gestor: FakeGestorPermisoNotificaciones(
          estadoActual: EstadoPermisoNotificacion.denegadoPermanentemente,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(TextosEs.recordatoriosPermisoNoConcedidoTitulo),
      findsOneWidget,
    );

    // Sin barrio activo.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefsSinBarrio =
        await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _tarjeta(
        prefs: prefsSinBarrio,
        programador: FakeProgramadorNotificacionesLocales(),
        gestor: FakeGestorPermisoNotificaciones(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.recordatoriosSinBarrioTitulo), findsOneWidget);

    // Error del dispositivo.
    await tester.pumpWidget(
      _tarjeta(
        prefs: prefsActivos,
        programador: FakeProgramadorNotificacionesLocales()
          ..errorAlProgramar = const ExcepcionProgramacionLocal('Fallo'),
        gestor: FakeGestorPermisoNotificaciones(
          estadoActual: EstadoPermisoNotificacion.concedido,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(TextosEs.recordatoriosErrorDispositivoTitulo),
      findsOneWidget,
    );
  });
}
