import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/barrios/application/barrio_activo_controller.dart';
import 'package:ecoruta_loja/features/barrios/application/catalogo_barrios_controller.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/horarios/application/horario_barrio_controller.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/hora_minuto.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:ecoruta_loja/features/horarios/domain/turno_recoleccion.dart';
import 'package:ecoruta_loja/features/recordatorios/application/providers.dart';
import 'package:ecoruta_loja/features/recordatorios/application/recordatorios_controller.dart';
import 'package:ecoruta_loja/features/recordatorios/data/preferencia_recordatorios_shared_prefs.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/anticipacion_recordatorio.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/configuracion_recordatorios.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/estado_permiso_notificacion.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/estado_recordatorios.dart';
import 'package:ecoruta_loja/features/recordatorios/domain/programador_notificaciones_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
  EstadoConsultaBarrio estado;

  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() async => estado;
}

class _FakeHorarioRepo implements HorarioBarriosRepository {
  _FakeHorarioRepo(this.porBarrio);
  final Map<String, EstadoHorarioBarrio> porBarrio;

  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async {
    return porBarrio[barrioId] ?? HorarioSinPublicar(barrioId: barrioId);
  }
}

Future<ProviderContainer> _crearContenedor({
  required SharedPreferences prefs,
  required FakeProgramadorNotificacionesLocales programador,
  required FakeGestorPermisoNotificaciones gestorPermiso,
  _FakeCatalogoRepo? catalogoRepo,
  _FakeHorarioRepo? horarioRepo,
  DateTime? ahoraUtc,
}) async {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      sharedPreferencesProvider.overrideWithValue(prefs),
      relojProvider.overrideWithValue(
        _RelojFijo(
          ahoraUtc ?? RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
        ),
      ),
      catalogoBarriosRepositoryProvider.overrideWithValue(
        catalogoRepo ??
            _FakeCatalogoRepo(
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
        horarioRepo ??
            _FakeHorarioRepo(
              <String, EstadoHorarioBarrio>{
                'san-sebastian': HorarioDisponible(
                  horario:
                      HorariosFixture.consultar(HorariosFixture.sanSebastian),
                ),
                'jipiro': HorarioDisponible(
                  horario: HorariosFixture.consultar(
                    HorariosFixture.jipiroVencido,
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
  );
  container.listen(recordatoriosControllerProvider, (_, __) {});
  await container.read(catalogoBarriosControllerProvider.future);
  await Future<void>.delayed(Duration.zero);
  await container.read(barrioActivoControllerProvider.future);
  await Future<void>.delayed(Duration.zero);
  await container.read(horarioBarrioControllerProvider.future);
  await Future<void>.delayed(Duration.zero);
  await container.read(recordatoriosControllerProvider.future);
  return container;
}

void main() {
  const String prefSanSebastian =
      '{"barrioId":"san-sebastian","nombreRespaldo":"San Sebastián","seleccionadoEl":"2026-11-20T11:00:00.000Z"}';

  group('US1 - Configuración y activación local', () {
    test('proyecta RecordatoriosSinConfigurar con anticipación sugerida 30 min',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ecoruta.barrio_activo.v1': prefSanSebastian,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final FakeProgramadorNotificacionesLocales programador =
          FakeProgramadorNotificacionesLocales();
      final FakeGestorPermisoNotificaciones gestor =
          FakeGestorPermisoNotificaciones(
        estadoActual: EstadoPermisoNotificacion.noSolicitado,
      );

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
      );
      addTearDown(container.dispose);

      final EstadoRecordatorios estado =
          container.read(recordatoriosControllerProvider).requireValue;

      expect(estado, isA<RecordatoriosSinConfigurar>());
      final RecordatoriosSinConfigurar sinConfig =
          estado as RecordatoriosSinConfigurar;
      expect(sinConfig.anticipacionSugerida, AnticipacionRecordatorio.min30);
      expect(sinConfig.avisosPreview, hasLength(3));
      expect(programador.programadas, isEmpty);
    });

    test('activa recordatorios locales, programa turnos y persiste localmente',
        () async {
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

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
      );

      final RecordatoriosController controller =
          container.read(recordatoriosControllerProvider.notifier);

      await controller.seleccionarAnticipacion(AnticipacionRecordatorio.h1);
      await controller.activarRecordatorios(
        solicitarExplicacionJustInTime: () async => true,
      );

      final EstadoRecordatorios estado =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(estado, isA<RecordatoriosActivos>());
      final RecordatoriosActivos activos = estado as RecordatoriosActivos;
      expect(activos.anticipacion, AnticipacionRecordatorio.h1);
      expect(activos.avisosProgramados, hasLength(3));
      expect(programador.programadas, hasLength(3));

      final PreferenciaRecordatoriosSharedPrefs store =
          PreferenciaRecordatoriosSharedPrefs(prefs: prefs);
      final ConfiguracionRecordatorios? guardada = await store.leer();
      expect(guardada, isNotNull);
      expect(guardada!.estado, EstadoConfiguracionLocal.activo);
      expect(guardada.anticipacion, AnticipacionRecordatorio.h1);
      expect(guardada.barrioIdVinculado, 'san-sebastian');

      container.dispose();

      final FakeProgramadorNotificacionesLocales programadorReapertura =
          FakeProgramadorNotificacionesLocales();
      final ProviderContainer containerReapertura = await _crearContenedor(
        prefs: prefs,
        programador: programadorReapertura,
        gestorPermiso: gestor,
      );
      addTearDown(containerReapertura.dispose);

      final EstadoRecordatorios estadoReabierto = containerReapertura
          .read(recordatoriosControllerProvider)
          .requireValue;
      expect(estadoReabierto, isA<RecordatoriosActivos>());
      expect(
        (estadoReabierto as RecordatoriosActivos).anticipacion,
        AnticipacionRecordatorio.h1,
      );
      expect(programadorReapertura.programadas, hasLength(3));
    });
  });

  group('US2 - Permisos just-in-time y alternativa visual', () {
    test('no solicita permiso en arranque y cancela si usuario elige Ahora no',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ecoruta.barrio_activo.v1': prefSanSebastian,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final FakeProgramadorNotificacionesLocales programador =
          FakeProgramadorNotificacionesLocales();
      final FakeGestorPermisoNotificaciones gestor =
          FakeGestorPermisoNotificaciones(
        estadoActual: EstadoPermisoNotificacion.noSolicitado,
      );

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
      );
      addTearDown(container.dispose);

      expect(gestor.solicitudesJustInTime, 0);
      expect(gestor.consultasEstado, greaterThanOrEqualTo(1));

      await container
          .read(recordatoriosControllerProvider.notifier)
          .activarRecordatorios(
            solicitarExplicacionJustInTime: () async => false,
          );

      expect(gestor.solicitudesJustInTime, 0);
      expect(programador.programadas, isEmpty);
      expect(
        container.read(recordatoriosControllerProvider).requireValue,
        isA<RecordatoriosSinConfigurar>(),
      );
    });

    test('maneja rechazo temporal, permanente, ajustes y revocación externa',
        () async {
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

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
      );
      addTearDown(container.dispose);

      final RecordatoriosController controller =
          container.read(recordatoriosControllerProvider.notifier);

      await controller.activarRecordatorios(
        solicitarExplicacionJustInTime: () async => true,
      );

      expect(gestor.solicitudesJustInTime, 1);
      expect(programador.programadas, isEmpty);
      final EstadoRecordatorios denegado =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(denegado, isA<RecordatoriosPermisoNoConcedido>());
      expect(
        (denegado as RecordatoriosPermisoNoConcedido).permiso,
        EstadoPermisoNotificacion.denegadoPermanentemente,
      );
      expect(denegado.avisosVisuales, isNotEmpty);

      // Actualiza anticipación en la alternativa visual sin programar en SO.
      await controller.seleccionarAnticipacion(AnticipacionRecordatorio.h2);
      final RecordatoriosPermisoNoConcedido actualizado = container
          .read(recordatoriosControllerProvider)
          .requireValue as RecordatoriosPermisoNoConcedido;
      expect(actualizado.anticipacion, AnticipacionRecordatorio.h2);
      expect(programador.programadas, isEmpty);

      // Usuario habilita permiso en ajustes y vuelve a la app.
      gestor.estadoAlVolverDeAjustes = EstadoPermisoNotificacion.concedido;
      await controller.abrirAjustesSistema();
      expect(gestor.aperturasAjustes, 1);
      await controller.revalidarEstadoYPermiso();

      expect(
        container.read(recordatoriosControllerProvider).requireValue,
        isA<RecordatoriosSinConfigurar>(),
      );

      // Activa ya con permiso concedido y luego sufre revocación externa.
      await controller.activarRecordatorios(
        solicitarExplicacionJustInTime: () async => true,
      );
      expect(programador.programadas, hasLength(3));
      expect(
        container.read(recordatoriosControllerProvider).requireValue,
        isA<RecordatoriosActivos>(),
      );

      gestor.estadoActual = EstadoPermisoNotificacion.denegadoPermanentemente;
      await controller.revalidarEstadoYPermiso();
      expect(
        container.read(recordatoriosControllerProvider).requireValue,
        isA<RecordatoriosPermisoNoConcedido>(),
      );
    });

    test('aisla vista previa en navegador web sin simular programación',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ecoruta.barrio_activo.v1': prefSanSebastian,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final FakeProgramadorNotificacionesLocales programador =
          FakeProgramadorNotificacionesLocales();
      final FakeGestorPermisoNotificaciones gestor =
          FakeGestorPermisoNotificaciones(
        estadoActual: EstadoPermisoNotificacion.noSoportadoPlataforma,
      );

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
      );
      addTearDown(container.dispose);

      final EstadoRecordatorios estado =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(estado, isA<RecordatoriosPermisoNoConcedido>());
      expect(
        (estado as RecordatoriosPermisoNoConcedido).permiso,
        EstadoPermisoNotificacion.noSoportadoPlataforma,
      );
      expect(gestor.solicitudesJustInTime, 0);
      expect(programador.programadas, isEmpty);
    });
  });

  group('US3 - Pausa, reinicio, cancelación y reconciliación', () {
    test(
        'pausa conservando anticipación, reanuda, cambia anticipación y cancela preservando permisoSolicitado',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ecoruta.barrio_activo.v1': prefSanSebastian,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final FakeProgramadorNotificacionesLocales programador =
          FakeProgramadorNotificacionesLocales();
      final FakeGestorPermisoNotificaciones gestor =
          FakeGestorPermisoNotificaciones(
        estadoActual: EstadoPermisoNotificacion.noSolicitado,
        resultadoAlSolicitar: EstadoPermisoNotificacion.concedido,
      );

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
      );
      addTearDown(container.dispose);

      final RecordatoriosController controller =
          container.read(recordatoriosControllerProvider.notifier);

      await controller.seleccionarAnticipacion(AnticipacionRecordatorio.h1);
      await controller.activarRecordatorios(
        solicitarExplicacionJustInTime: () async => true,
      );
      expect(programador.programadas, hasLength(3));

      // Pausar cancela en el SO y conserva anticipación.
      await controller.pausarRecordatorios();
      expect(programador.programadas, isEmpty);
      final EstadoRecordatorios pausados =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(pausados, isA<RecordatoriosPausados>());
      expect(
        (pausados as RecordatoriosPausados).anticipacion,
        AnticipacionRecordatorio.h1,
      );

      // Reanudar reprograma con la anticipación guardada.
      await controller.reanudarRecordatorios(
        solicitarExplicacionJustInTime: () async => true,
      );
      expect(programador.programadas, hasLength(3));
      expect(
        container.read(recordatoriosControllerProvider).requireValue,
        isA<RecordatoriosActivos>(),
      );

      // Cambio rápido de anticipación serializado.
      await Future.wait(<Future<void>>[
        controller.seleccionarAnticipacion(AnticipacionRecordatorio.min15),
        controller.seleccionarAnticipacion(AnticipacionRecordatorio.h2),
      ]);
      final RecordatoriosActivos trasCambio = container
          .read(recordatoriosControllerProvider)
          .requireValue as RecordatoriosActivos;
      expect(trasCambio.anticipacion, AnticipacionRecordatorio.h2);
      expect(programador.programadas, hasLength(3));

      // Cancelar definitivamente limpia SO y conserva permisoSolicitadoPreviamente (U1).
      await controller.cancelarRecordatorios();
      expect(programador.programadas, isEmpty);
      expect(
        container.read(recordatoriosControllerProvider).requireValue,
        isA<RecordatoriosSinConfigurar>(),
      );
      final PreferenciaRecordatoriosSharedPrefs store =
          PreferenciaRecordatoriosSharedPrefs(prefs: prefs);
      final ConfiguracionRecordatorios? guardada = await store.leer();
      expect(guardada!.estado, EstadoConfiguracionLocal.sinConfigurar);
      expect(guardada.barrioIdVinculado, isNull);
      expect(guardada.permisoSolicitadoPreviamente, isTrue);
    });

    test(
        'reconcilia al cambiar de barrio (programable y no programable) y al actualizar horarios o retirar barrio',
        () async {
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
      final _FakeCatalogoRepo catalogoRepo = _FakeCatalogoRepo(
        ConsultaDisponible(
          barrios: <BarrioConsultado>[
            BarriosFixture.consultar(BarriosFixture.sanSebastian),
            BarriosFixture.consultar(BarriosFixture.jipiro),
            BarriosFixture.consultar(BarriosFixture.noConfirmado),
          ],
          origen: OrigenDato.servidor,
        ),
      );
      final Map<String, EstadoHorarioBarrio> mapasHorario =
          <String, EstadoHorarioBarrio>{
        'san-sebastian': HorarioDisponible(
          horario: HorariosFixture.consultar(HorariosFixture.sanSebastian),
        ),
        'jipiro': HorarioDisponible(
          horario: HorariosFixture.consultar(
            HorariosFixture.jipiroVencido,
            ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
          ),
        ),
        'motupe-norte': HorarioDisponible(
          horario: HorariosFixture.consultar(
            HorariosFixture.motupeNoConfirmado,
          ),
        ),
      };
      final _FakeHorarioRepo horarioRepo = _FakeHorarioRepo(mapasHorario);

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
        catalogoRepo: catalogoRepo,
        horarioRepo: horarioRepo,
      );
      addTearDown(container.dispose);

      await container
          .read(recordatoriosControllerProvider.notifier)
          .activarRecordatorios(
            solicitarExplicacionJustInTime: () async => true,
          );
      expect(programador.programadas, hasLength(3));

      // Cambia a Jipiro (2 turnos, programable).
      await container
          .read(barrioActivoControllerProvider.notifier)
          .seleccionarBarrio(BarriosFixture.consultar(BarriosFixture.jipiro));
      await Future<void>.delayed(Duration.zero);
      await container.read(horarioBarrioControllerProvider.future);
      await Future<void>.delayed(Duration.zero);
      await container.read(recordatoriosControllerProvider.future);

      final EstadoRecordatorios enJipiro =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(enJipiro, isA<RecordatoriosActivos>());
      expect(
        (enJipiro as RecordatoriosActivos).avisoReconciliacion,
        TextosEs.recordatoriosActualizadosBarrio('Jipiro'),
      );
      expect(programador.programadas, hasLength(2));
      expect(
        programador.programadas.every(
          (NotificacionProgramadaFake n) => n.nombreBarrio == 'Jipiro',
        ),
        isTrue,
      );

      // Cambia horario de Jipiro en 002 (1 turno) y recarga.
      mapasHorario['jipiro'] = HorarioDisponible(
        horario: HorariosFixture.consultar(
          HorarioBarrio(
            barrioId: 'jipiro',
            turnos: const <TurnoRecoleccion>[
              TurnoRecoleccion(
                diaSemana: 4,
                horaInicioEstimada: HoraMinuto(hora: 10, minuto: 0),
                horaFinEstimada: HoraMinuto(hora: 12, minuto: 0),
                nombreFunda: 'Funda azul (reciclables)',
                claveColorFunda: 'azul',
              ),
            ],
            estadoConfirmacion: EstadoConfirmacion.confirmado,
            fuente: RecordatoriosFixture.fuenteEjemplo,
            actualizadoEl: DateTime.utc(2026, 11, 18, 12),
            activo: true,
          ),
          ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
        ),
      );
      await container
          .read(horarioBarrioControllerProvider.notifier)
          .reintentar();
      await Future<void>.delayed(Duration.zero);
      await container.read(recordatoriosControllerProvider.future);

      final RecordatoriosActivos trasCambioHorario = container
          .read(recordatoriosControllerProvider)
          .requireValue as RecordatoriosActivos;
      expect(
        trasCambioHorario.avisoReconciliacion,
        TextosEs.recordatoriosActualizadosHorario,
      );
      expect(programador.programadas, hasLength(1));

      // Jipiro desaparece del catálogo (BarrioYaNoVigente) -> cancela todo.
      catalogoRepo.estado = ConsultaDisponible(
        barrios: <BarrioConsultado>[
          BarriosFixture.consultar(BarriosFixture.sanSebastian),
        ],
        origen: OrigenDato.servidor,
      );
      await container
          .read(catalogoBarriosControllerProvider.notifier)
          .reintentar();
      await Future<void>.delayed(Duration.zero);
      await container.read(recordatoriosControllerProvider.future);

      expect(programador.programadas, isEmpty);
      final EstadoRecordatorios retirado =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(retirado, isA<RecordatoriosSinBarrioActivo>());
      expect(
        (retirado as RecordatoriosSinBarrioActivo).motivo,
        MotivoSinBarrio.yaNoVigente,
      );
    });
  });

  group('US4 - Verificabilidad, caché/vencidos y errores del dispositivo', () {
    test(
        'Sin barrio activo cancela en BarrioSinSeleccion pero conserva en NoVerificable (I2)',
        () async {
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
      final _FakeCatalogoRepo catalogoRepo = _FakeCatalogoRepo(
        ConsultaDisponible(
          barrios: <BarrioConsultado>[
            BarriosFixture.consultar(BarriosFixture.sanSebastian),
          ],
          origen: OrigenDato.servidor,
        ),
      );

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
        catalogoRepo: catalogoRepo,
      );
      addTearDown(container.dispose);

      await container
          .read(recordatoriosControllerProvider.notifier)
          .activarRecordatorios(
            solicitarExplicacionJustInTime: () async => true,
          );
      expect(programador.programadas, hasLength(3));

      // Error temporal de red -> BarrioNoVerificable NO borra alertas programadas.
      catalogoRepo.estado = const ConsultaError(tipo: TipoError.tiempoAgotado);
      await container
          .read(catalogoBarriosControllerProvider.notifier)
          .reintentar();
      await Future<void>.delayed(Duration.zero);
      await container.read(recordatoriosControllerProvider.future);

      final EstadoRecordatorios noVerificable =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(noVerificable, isA<RecordatoriosSinBarrioActivo>());
      expect(
        (noVerificable as RecordatoriosSinBarrioActivo).motivo,
        MotivoSinBarrio.noVerificable,
      );
      expect(programador.programadas, hasLength(3));
    });

    test('bloquea noConfirmado e incompleto y maneja calendario mixto (I1)',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ecoruta.barrio_activo.v1':
            '{"barrioId":"motupe-norte","nombreRespaldo":"Motupe Sector Norte","seleccionadoEl":"2026-11-20T11:00:00.000Z"}',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final FakeProgramadorNotificacionesLocales programador =
          FakeProgramadorNotificacionesLocales();
      final FakeGestorPermisoNotificaciones gestor =
          FakeGestorPermisoNotificaciones(
        estadoActual: EstadoPermisoNotificacion.concedido,
      );

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
      );

      final EstadoRecordatorios enMotupe =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(enMotupe, isA<RecordatoriosSinHorariosProgramables>());
      expect(
        (enMotupe as RecordatoriosSinHorariosProgramables).motivo,
        MotivoSinHorariosProgramables.barrioNoConfirmado,
      );
      expect(programador.programadas, isEmpty);
      container.dispose();

      // Calendario mixto: programa turno válido y excluye turno sin ventana.
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ecoruta.barrio_activo.v1': prefSanSebastian,
      });
      final SharedPreferences prefsMixto =
          await SharedPreferences.getInstance();
      final FakeProgramadorNotificacionesLocales programadorMixto =
          FakeProgramadorNotificacionesLocales();
      final ProviderContainer containerMixto = await _crearContenedor(
        prefs: prefsMixto,
        programador: programadorMixto,
        gestorPermiso: gestor,
        horarioRepo: _FakeHorarioRepo(<String, EstadoHorarioBarrio>{
          'san-sebastian': HorarioDisponible(
            horario: HorariosFixture.consultar(
              RecordatoriosFixture.horarioMixto,
              ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
            ),
          ),
        }),
      );
      addTearDown(containerMixto.dispose);

      await containerMixto
          .read(recordatoriosControllerProvider.notifier)
          .activarRecordatorios(
            solicitarExplicacionJustInTime: () async => true,
          );

      final RecordatoriosActivos activosMixtos = containerMixto
          .read(recordatoriosControllerProvider)
          .requireValue as RecordatoriosActivos;
      expect(activosMixtos.avisosProgramados, hasLength(1));
      expect(activosMixtos.advertencia.cantidadTurnosExcluidos, 1);
      expect(programadorMixto.programadas, hasLength(1));
    });

    test(
        'permite programar en caché/vencidos (>30 días) con advertencia persistente (Q4)',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ecoruta.barrio_activo.v1':
            '{"barrioId":"jipiro","nombreRespaldo":"Jipiro","seleccionadoEl":"2026-11-20T11:00:00.000Z"}',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final FakeProgramadorNotificacionesLocales programador =
          FakeProgramadorNotificacionesLocales();
      final FakeGestorPermisoNotificaciones gestor =
          FakeGestorPermisoNotificaciones(
        estadoActual: EstadoPermisoNotificacion.concedido,
      );

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
        catalogoRepo: _FakeCatalogoRepo(
          ConsultaDisponible(
            barrios: <BarrioConsultado>[
              BarriosFixture.consultar(
                BarriosFixture.jipiro,
                origen: OrigenDato.cache,
              ),
            ],
            origen: OrigenDato.cache,
          ),
        ),
        horarioRepo: _FakeHorarioRepo(<String, EstadoHorarioBarrio>{
          'jipiro': HorarioDisponible(
            horario: HorariosFixture.consultar(
              HorariosFixture.jipiroVencido,
              origen: OrigenDato.cache,
              ahoraUtc: RecordatoriosFixture.fechaReferenciaAntesDelTurnoUtc,
            ),
          ),
        }),
      );
      addTearDown(container.dispose);

      await container
          .read(recordatoriosControllerProvider.notifier)
          .activarRecordatorios(
            solicitarExplicacionJustInTime: () async => true,
          );

      final EstadoRecordatorios estado =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(estado, isA<RecordatoriosActivos>());
      final RecordatoriosActivos activos = estado as RecordatoriosActivos;
      expect(activos.advertencia.desdeCache, isTrue);
      expect(activos.advertencia.horarioVencido, isTrue);
      expect(programador.programadas, hasLength(2));
      expect(
        programador.programadas
            .every((NotificacionProgramadaFake n) => n.datosConAdvertencia),
        isTrue,
      );
    });

    test(
        'reporta RecordatoriosErrorDispositivo si falla programar o cancelar sin mentir',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'ecoruta.barrio_activo.v1': prefSanSebastian,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final FakeProgramadorNotificacionesLocales programador =
          FakeProgramadorNotificacionesLocales()
            ..errorAlProgramar =
                const ExcepcionProgramacionLocal('Alarma rechazada por el SO');
      final FakeGestorPermisoNotificaciones gestor =
          FakeGestorPermisoNotificaciones(
        estadoActual: EstadoPermisoNotificacion.concedido,
      );

      final ProviderContainer container = await _crearContenedor(
        prefs: prefs,
        programador: programador,
        gestorPermiso: gestor,
      );
      addTearDown(container.dispose);

      final RecordatoriosController controller =
          container.read(recordatoriosControllerProvider.notifier);

      await controller.activarRecordatorios(
        solicitarExplicacionJustInTime: () async => true,
      );

      final EstadoRecordatorios errorProg =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(errorProg, isA<RecordatoriosErrorDispositivo>());
      expect(
        (errorProg as RecordatoriosErrorDispositivo).operacion,
        TipoOperacionRecordatorio.programar,
      );

      // Reintenta sin error -> activa correctamente, luego falla al cancelar.
      programador.errorAlProgramar = null;
      await controller.reprogramarRecordatorios();
      expect(
        container.read(recordatoriosControllerProvider).requireValue,
        isA<RecordatoriosActivos>(),
      );

      programador.errorAlCancelar =
          const ExcepcionProgramacionLocal('No se pudo limpiar la alarma');
      await controller.cancelarRecordatorios();
      final EstadoRecordatorios errorCancel =
          container.read(recordatoriosControllerProvider).requireValue;
      expect(errorCancel, isA<RecordatoriosErrorDispositivo>());
      expect(
        (errorCancel as RecordatoriosErrorDispositivo).operacion,
        TipoOperacionRecordatorio.cancelar,
      );
    });
  });
}
