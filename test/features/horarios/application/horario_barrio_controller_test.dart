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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/barrios_fixture.dart';
import '../../../fixtures/horarios_fixture.dart';

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

class _CatalogoControlado implements CatalogoBarriosRepository {
  _CatalogoControlado(this._estado);
  final EstadoConsultaBarrio _estado;

  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() async => _estado;
}

class _StoreMemoria implements PreferenciaBarrioStore {
  _StoreMemoria([this._pref]);
  PreferenciaBarrioUsuario? _pref;

  @override
  Future<void> borrar() async {
    _pref = null;
  }

  @override
  Future<void> guardar(PreferenciaBarrioUsuario p) async {
    _pref = p;
  }

  @override
  Future<PreferenciaBarrioUsuario?> leer() async => _pref;
}

class _HorarioRepoControlado implements HorarioBarriosRepository {
  _HorarioRepoControlado(this._fn);
  final Future<EstadoHorarioBarrio> Function(String barrioId) _fn;

  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) =>
      _fn(barrioId);
}

void main() {
  group('HorarioBarrioController', () {
    test(
        'recarga inmediatamente al cambiar de barrio y no arrastra datos previos',
        () async {
      final _StoreMemoria store = _StoreMemoria(
        PreferenciaBarrioUsuario(
          barrioId: 'san-sebastian',
          nombreRespaldo: 'San Sebastián',
          seleccionadoEl: HorariosFixture.fechaReferenciaUtc,
        ),
      );
      final _CatalogoControlado catalogoRepo = _CatalogoControlado(
        ConsultaDisponible(
          barrios: <BarrioConsultado>[
            BarriosFixture.consultar(BarriosFixture.sanSebastian),
            BarriosFixture.consultar(BarriosFixture.jipiro),
            BarriosFixture.consultar(BarriosFixture.laPraderaSinParroquia),
          ],
          origen: OrigenDato.servidor,
        ),
      );

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          relojProvider.overrideWithValue(
            _RelojFijo(HorariosFixture.fechaReferenciaUtc),
          ),
          preferenciaBarrioStoreProvider.overrideWithValue(store),
          catalogoBarriosRepositoryProvider.overrideWithValue(catalogoRepo),
          horarioBarriosRepositoryProvider.overrideWithValue(
            _HorarioRepoControlado((String barrioId) async {
              if (barrioId == 'san-sebastian') {
                return HorarioDisponible(
                  horario: HorariosFixture.consultar(
                    HorariosFixture.sanSebastian,
                  ),
                );
              }
              return HorarioSinPublicar(barrioId: barrioId);
            }),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(horarioBarrioControllerProvider, (_, __) {});

      // Resolver catálogo y barrio activo primero.
      await container.read(catalogoBarriosControllerProvider.future);
      await Future<void>.delayed(Duration.zero);
      await container.read(barrioActivoControllerProvider.future);
      await Future<void>.delayed(Duration.zero);

      final EstadoHorarioBarrio inicial =
          await container.read(horarioBarrioControllerProvider.future);
      expect(inicial, isA<HorarioDisponible>());
      expect(
        (inicial as HorarioDisponible).horario.horario.barrioId,
        'san-sebastian',
      );

      // Cambia a un barrio sin calendario publicado.
      await container
          .read(barrioActivoControllerProvider.notifier)
          .seleccionarBarrio(
            BarriosFixture.consultar(BarriosFixture.laPraderaSinParroquia),
          );
      await Future<void>.delayed(Duration.zero);

      final EstadoHorarioBarrio nuevo =
          await container.read(horarioBarrioControllerProvider.future);
      expect(nuevo, isA<HorarioSinPublicar>());
      expect((nuevo as HorarioSinPublicar).barrioId, 'la-pradera');
    });

    test('ignora respuestas tardías de un barrio anterior al cambiar rápido',
        () async {
      final Completer<EstadoHorarioBarrio> lentoSanSebas =
          Completer<EstadoHorarioBarrio>();
      final _StoreMemoria store = _StoreMemoria(
        PreferenciaBarrioUsuario(
          barrioId: 'san-sebastian',
          nombreRespaldo: 'San Sebastián',
          seleccionadoEl: HorariosFixture.fechaReferenciaUtc,
        ),
      );
      final _CatalogoControlado catalogoRepo = _CatalogoControlado(
        ConsultaDisponible(
          barrios: <BarrioConsultado>[
            BarriosFixture.consultar(BarriosFixture.sanSebastian),
            BarriosFixture.consultar(BarriosFixture.jipiro),
          ],
          origen: OrigenDato.servidor,
        ),
      );

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          relojProvider.overrideWithValue(
            _RelojFijo(HorariosFixture.fechaReferenciaUtc),
          ),
          preferenciaBarrioStoreProvider.overrideWithValue(store),
          catalogoBarriosRepositoryProvider.overrideWithValue(catalogoRepo),
          horarioBarriosRepositoryProvider.overrideWithValue(
            _HorarioRepoControlado((String barrioId) {
              if (barrioId == 'san-sebastian') {
                return lentoSanSebas.future;
              }
              return Future<EstadoHorarioBarrio>.value(
                HorarioDisponible(
                  horario: HorariosFixture.consultar(
                    HorariosFixture.jipiroVencido,
                  ),
                ),
              );
            }),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Dispara la carga lenta de San Sebastián.
      container.listen(horarioBarrioControllerProvider, (_, __) {});
      await container.read(barrioActivoControllerProvider.future);
      await Future<void>.delayed(Duration.zero);

      // Antes de que responda San Sebastián, cambia a Jipiro.
      await container
          .read(barrioActivoControllerProvider.notifier)
          .seleccionarBarrio(BarriosFixture.consultar(BarriosFixture.jipiro));
      await Future<void>.delayed(Duration.zero);

      // Ahora responde tardíamente San Sebastián.
      lentoSanSebas.complete(
        HorarioDisponible(
          horario: HorariosFixture.consultar(HorariosFixture.sanSebastian),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      final EstadoHorarioBarrio actual =
          await container.read(horarioBarrioControllerProvider.future);
      expect(actual, isA<HorarioDisponible>());
      expect((actual as HorarioDisponible).horario.horario.barrioId, 'jipiro');
    });

    test('vuelve a HorarioCargando cuando no hay barrio activo', () async {
      final _StoreMemoria store = _StoreMemoria();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          preferenciaBarrioStoreProvider.overrideWithValue(store),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            _CatalogoControlado(
              const ConsultaCatalogoVacio(origen: OrigenDato.servidor),
            ),
          ),
          horarioBarriosRepositoryProvider.overrideWithValue(
            _HorarioRepoControlado(
              (String id) async => HorarioSinPublicar(barrioId: id),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(horarioBarrioControllerProvider, (_, __) {});

      await container.read(catalogoBarriosControllerProvider.future);
      await Future<void>.delayed(Duration.zero);
      await container.read(barrioActivoControllerProvider.future);
      await Future<void>.delayed(Duration.zero);

      final EstadoHorarioBarrio estado =
          await container.read(horarioBarrioControllerProvider.future);
      expect(estado, isA<HorarioCargando>());
    });
  });
}
