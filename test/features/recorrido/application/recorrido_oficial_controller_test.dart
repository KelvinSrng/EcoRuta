import 'dart:async';

import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/features/barrios/application/barrio_activo_controller.dart';
import 'package:ecoruta_loja/features/barrios/application/catalogo_barrios_controller.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/barrios/domain/preferencia_barrio_store.dart';
import 'package:ecoruta_loja/features/barrios/domain/preferencia_barrio_usuario.dart';
import 'package:ecoruta_loja/features/horarios/application/horario_barrio_controller.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:ecoruta_loja/features/recorrido/application/providers.dart';
import 'package:ecoruta_loja/features/recorrido/application/recorrido_oficial_controller.dart';
import 'package:ecoruta_loja/features/recorrido/domain/consulta_estado_recorrido.dart';
import 'package:ecoruta_loja/features/recorrido/domain/recorrido_oficial_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
  _FakeCatalogoRepo(this.handler);
  final Future<EstadoConsultaBarrio> Function() handler;
  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() => handler();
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
  _FakeHorarioRepo(this.handler);
  final Future<EstadoHorarioBarrio> Function(String barrioId) handler;
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) =>
      handler(barrioId);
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
  test('carga estado oficial vigente y adjunta apoyo opcional de 002',
      () async {
    final ProviderContainer container = ProviderContainer(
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
            () async => ConsultaDisponible(
              barrios: <BarrioConsultado>[
                BarriosFixture.consultar(BarriosFixture.sanSebastian),
              ],
              origen: OrigenDato.servidor,
            ),
          ),
        ),
        horarioBarriosRepositoryProvider.overrideWithValue(
          _FakeHorarioRepo((String _) async {
            return HorarioDisponible(
              horario: HorariosFixture.consultar(HorariosFixture.sanSebastian),
            );
          }),
        ),
        recorridoOficialRepositoryProvider.overrideWithValue(
          _FakeRecorridoRepo((String _, String nombreBarrio) async {
            return RecorridoPublicadoDisponible(
              publicacion: RecorridoFixture.verificar(
                RecorridoFixture.sanSebastianEnRecorrido,
              ),
              nombreBarrio: nombreBarrio,
            );
          }),
        ),
      ],
    );
    addTearDown(container.dispose);

    container.listen(recorridoOficialControllerProvider, (_, __) {});
    await container.read(catalogoBarriosControllerProvider.future);
    await Future<void>.delayed(Duration.zero);
    await container.read(barrioActivoControllerProvider.future);
    await Future<void>.delayed(Duration.zero);
    await container.read(horarioBarrioControllerProvider.future);
    await Future<void>.delayed(Duration.zero);

    final EstadoConsultaRecorrido estado =
        await container.read(recorridoOficialControllerProvider.future);

    expect(estado, isA<RecorridoPublicadoDisponible>());
    final RecorridoPublicadoDisponible disp =
        estado as RecorridoPublicadoDisponible;
    expect(disp.nombreBarrio, 'San Sebastián');
    expect(disp.horarioApoyo, isNotNull);
  });

  test('no bloquea consulta de recorrido si 002 aún está cargando', () async {
    final Completer<EstadoHorarioBarrio> horarioLento =
        Completer<EstadoHorarioBarrio>();

    final ProviderContainer container = ProviderContainer(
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
            () async => ConsultaDisponible(
              barrios: <BarrioConsultado>[
                BarriosFixture.consultar(BarriosFixture.sanSebastian),
              ],
              origen: OrigenDato.servidor,
            ),
          ),
        ),
        horarioBarriosRepositoryProvider.overrideWithValue(
          _FakeHorarioRepo((String _) => horarioLento.future),
        ),
        recorridoOficialRepositoryProvider.overrideWithValue(
          _FakeRecorridoRepo((String _, String nombre) async {
            return RecorridoPublicadoDisponible(
              publicacion: RecorridoFixture.verificar(
                RecorridoFixture.sanSebastianEnRecorrido,
              ),
              nombreBarrio: nombre,
            );
          }),
        ),
      ],
    );
    addTearDown(() async {
      if (!horarioLento.isCompleted) {
        horarioLento
            .complete(const HorarioSinPublicar(barrioId: 'san-sebastian'));
      }
      await Future<void>.delayed(Duration.zero);
      container.dispose();
    });

    container.listen(recorridoOficialControllerProvider, (_, __) {});
    await container.read(catalogoBarriosControllerProvider.future);
    await Future<void>.delayed(Duration.zero);
    await container.read(barrioActivoControllerProvider.future);
    await Future<void>.delayed(Duration.zero);

    final EstadoConsultaRecorrido estado =
        await container.read(recorridoOficialControllerProvider.future);
    expect(estado, isA<RecorridoPublicadoDisponible>());
  });

  test(
      'mapea BarrioSinSeleccion, BarrioYaNoVigente y BarrioNoVerificable a RecorridoSinBarrioActivo',
      () async {
    Future<EstadoConsultaRecorrido> probarConCatalogo({
      required PreferenciaBarrioUsuario? pref,
      required EstadoConsultaBarrio catalogo,
    }) async {
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          preferenciaBarrioStoreProvider.overrideWithValue(_StoreMemoria(pref)),
          catalogoBarriosRepositoryProvider
              .overrideWithValue(_FakeCatalogoRepo(() async => catalogo)),
          horarioBarriosRepositoryProvider.overrideWithValue(
            _FakeHorarioRepo(
                (String id) async => HorarioSinPublicar(barrioId: id)),
          ),
          recorridoOficialRepositoryProvider.overrideWithValue(
            _FakeRecorridoRepo((String id, String nombre) async {
              return RecorridoSinSeguimientoPublicado(
                barrioId: id,
                nombreBarrio: nombre,
              );
            }),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(recorridoOficialControllerProvider, (_, __) {});
      await container.read(catalogoBarriosControllerProvider.future);
      await Future<void>.delayed(Duration.zero);
      await container.read(barrioActivoControllerProvider.future);
      await Future<void>.delayed(Duration.zero);
      return container.read(recorridoOficialControllerProvider.future);
    }

    final EstadoConsultaRecorrido sinSeleccion = await probarConCatalogo(
      pref: null,
      catalogo: ConsultaDisponible(
        barrios: <BarrioConsultado>[
          BarriosFixture.consultar(BarriosFixture.sanSebastian),
        ],
        origen: OrigenDato.servidor,
      ),
    );
    expect(sinSeleccion, isA<RecorridoSinBarrioActivo>());
    expect(
      (sinSeleccion as RecorridoSinBarrioActivo).motivo,
      MotivoSinBarrioRecorrido.sinSeleccion,
    );

    final EstadoConsultaRecorrido yaNoVigente = await probarConCatalogo(
      pref: PreferenciaBarrioUsuario(
        barrioId: 'retirado',
        nombreRespaldo: 'Antiguo',
        seleccionadoEl: RecorridoFixture.fechaReferenciaUtc,
      ),
      catalogo: ConsultaDisponible(
        barrios: <BarrioConsultado>[
          BarriosFixture.consultar(BarriosFixture.sanSebastian),
        ],
        origen: OrigenDato.servidor,
      ),
    );
    expect(yaNoVigente, isA<RecorridoSinBarrioActivo>());
    expect(
      (yaNoVigente as RecorridoSinBarrioActivo).motivo,
      MotivoSinBarrioRecorrido.yaNoVigente,
    );

    final EstadoConsultaRecorrido noVerificable = await probarConCatalogo(
      pref: PreferenciaBarrioUsuario(
        barrioId: 'san-sebastian',
        nombreRespaldo: 'San Sebastián',
        seleccionadoEl: RecorridoFixture.fechaReferenciaUtc,
      ),
      catalogo: const ConsultaSinConexionSinDatos(),
    );
    expect(noVerificable, isA<RecorridoSinBarrioActivo>());
    expect(
      (noVerificable as RecorridoSinBarrioActivo).motivo,
      MotivoSinBarrioRecorrido.noVerificable,
    );
  });

  test('BarrioResolviendo mantiene RecorridoCargando', () async {
    final Completer<EstadoConsultaBarrio> catalogoPendiente =
        Completer<EstadoConsultaBarrio>();
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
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
          _FakeCatalogoRepo(() => catalogoPendiente.future),
        ),
        horarioBarriosRepositoryProvider.overrideWithValue(
          _FakeHorarioRepo(
              (String id) async => HorarioSinPublicar(barrioId: id)),
        ),
        recorridoOficialRepositoryProvider.overrideWithValue(
          _FakeRecorridoRepo((String id, String nombre) async {
            return RecorridoSinSeguimientoPublicado(
              barrioId: id,
              nombreBarrio: nombre,
            );
          }),
        ),
      ],
    );
    addTearDown(() async {
      if (!catalogoPendiente.isCompleted) {
        catalogoPendiente.complete(const ConsultaSinConexionSinDatos());
      }
      await Future<void>.delayed(Duration.zero);
      container.dispose();
    });

    container.listen(recorridoOficialControllerProvider, (_, __) {});
    await container.read(barrioActivoControllerProvider.future);
    await Future<void>.delayed(Duration.zero);

    final EstadoConsultaRecorrido estado =
        await container.read(recorridoOficialControllerProvider.future);
    expect(estado, isA<RecorridoCargando>());
  });

  test(
      'cambio de barrio A -> B invalida petición lenta de A mediante ticket sin mezclar datos',
      () async {
    final Completer<EstadoConsultaRecorrido> respuestaLentaBarrioA =
        Completer<EstadoConsultaRecorrido>();
    final _StoreMemoria store = _StoreMemoria(
      PreferenciaBarrioUsuario(
        barrioId: 'san-sebastian',
        nombreRespaldo: 'San Sebastián',
        seleccionadoEl: RecorridoFixture.fechaReferenciaUtc,
      ),
    );

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        relojProvider.overrideWithValue(
          _RelojFijo(RecorridoFixture.fechaReferenciaUtc),
        ),
        preferenciaBarrioStoreProvider.overrideWithValue(store),
        catalogoBarriosRepositoryProvider.overrideWithValue(
          _FakeCatalogoRepo(
            () async => ConsultaDisponible(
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
              (String id) async => HorarioSinPublicar(barrioId: id)),
        ),
        recorridoOficialRepositoryProvider.overrideWithValue(
          _FakeRecorridoRepo((String barrioId, String nombre) async {
            if (barrioId == 'san-sebastian') {
              return respuestaLentaBarrioA.future;
            }
            return RecorridoSinSeguimientoPublicado(
              barrioId: barrioId,
              nombreBarrio: nombre,
            );
          }),
        ),
      ],
    );
    addTearDown(() async {
      if (!respuestaLentaBarrioA.isCompleted) {
        respuestaLentaBarrioA.complete(
          const RecorridoSinSeguimientoPublicado(
            barrioId: 'san-sebastian',
            nombreBarrio: 'San Sebastián',
          ),
        );
      }
      await Future<void>.delayed(Duration.zero);
      container.dispose();
    });

    container.listen(recorridoOficialControllerProvider, (_, __) {});
    await container.read(catalogoBarriosControllerProvider.future);
    await Future<void>.delayed(Duration.zero);
    await container.read(barrioActivoControllerProvider.future);
    await Future<void>.delayed(Duration.zero);

    await container
        .read(barrioActivoControllerProvider.notifier)
        .seleccionarBarrio(BarriosFixture.consultar(BarriosFixture.jipiro));
    await Future<void>.delayed(Duration.zero);

    // Completar tarde la respuesta de A: no debe pisar a B.
    respuestaLentaBarrioA.complete(
      RecorridoPublicadoDisponible(
        publicacion: RecorridoFixture.verificar(
          RecorridoFixture.sanSebastianEnRecorrido,
        ),
        nombreBarrio: 'San Sebastián',
      ),
    );
    await Future<void>.delayed(Duration.zero);

    final EstadoConsultaRecorrido finalB =
        await container.read(recorridoOficialControllerProvider.future);
    expect(finalB, isA<RecorridoSinSeguimientoPublicado>());
    expect(
      (finalB as RecorridoSinSeguimientoPublicado).barrioId,
      'jipiro',
    );
  });
}
