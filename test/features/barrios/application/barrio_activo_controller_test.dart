import 'dart:async';

import 'package:ecoruta_loja/core/reloj/reloj.dart';
import 'package:ecoruta_loja/features/barrios/application/barrio_activo_controller.dart';
import 'package:ecoruta_loja/features/barrios/application/catalogo_barrios_controller.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_barrio_activo.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/barrios/domain/preferencia_barrio_store.dart';
import 'package:ecoruta_loja/features/barrios/domain/preferencia_barrio_usuario.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/barrios_fixture.dart';

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

class _RepoControlado implements CatalogoBarriosRepository {
  _RepoControlado(this._fn);
  final Future<EstadoConsultaBarrio> Function() _fn;

  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() => _fn();
}

class _StoreMemoria implements PreferenciaBarrioStore {
  _StoreMemoria([this.preferencia]);
  PreferenciaBarrioUsuario? preferencia;
  int llamadasBorrar = 0;

  @override
  Future<void> borrar() async {
    llamadasBorrar++;
    preferencia = null;
  }

  @override
  Future<void> guardar(PreferenciaBarrioUsuario p) async {
    preferencia = p;
  }

  @override
  Future<PreferenciaBarrioUsuario?> leer() async => preferencia;
}

void main() {
  group('BarrioActivoController', () {
    test('inicia en BarrioSinSeleccion cuando no hay preferencia', () async {
      final _StoreMemoria store = _StoreMemoria();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          preferenciaBarrioStoreProvider.overrideWithValue(store),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            _RepoControlado(
              () async => ConsultaDisponible(
                barrios: <BarrioConsultado>[
                  BarriosFixture.consultar(BarriosFixture.sanSebastian),
                ],
                origen: OrigenDato.servidor,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final EstadoBarrioActivo estado =
          await container.read(barrioActivoControllerProvider.future);
      expect(estado, isA<BarrioSinSeleccion>());
    });

    test('pasa por BarrioResolviendo y luego a BarrioActivo', () async {
      final Completer<EstadoConsultaBarrio> completer =
          Completer<EstadoConsultaBarrio>();
      final _StoreMemoria store = _StoreMemoria(
        PreferenciaBarrioUsuario(
          barrioId: 'san-sebastian',
          nombreRespaldo: 'San Sebastián',
          seleccionadoEl: BarriosFixture.fechaReferencia,
        ),
      );
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          preferenciaBarrioStoreProvider.overrideWithValue(store),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            _RepoControlado(() => completer.future),
          ),
        ],
      );
      addTearDown(container.dispose);

      final EstadoBarrioActivo inicial =
          await container.read(barrioActivoControllerProvider.future);
      expect(inicial, isA<BarrioResolviendo>());

      completer.complete(
        ConsultaDisponible(
          barrios: <BarrioConsultado>[
            BarriosFixture.consultar(BarriosFixture.sanSebastian),
          ],
          origen: OrigenDato.servidor,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      final EstadoBarrioActivo resuelto =
          await container.read(barrioActivoControllerProvider.future);
      expect(resuelto, isA<BarrioActivo>());
      expect(
        (resuelto as BarrioActivo).barrio.barrio.id,
        'san-sebastian',
      );
    });

    test(
        'resuelve BarrioYaNoVigente conservando la preferencia hasta elegir otro barrio',
        () async {
      final _StoreMemoria store = _StoreMemoria(
        PreferenciaBarrioUsuario(
          barrioId: 'barrio-retirado',
          nombreRespaldo: 'Sector Antiguo',
          seleccionadoEl: BarriosFixture.fechaReferencia,
        ),
      );
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          relojProvider.overrideWithValue(
            _RelojFijo(BarriosFixture.fechaReferencia),
          ),
          preferenciaBarrioStoreProvider.overrideWithValue(store),
          catalogoBarriosRepositoryProvider.overrideWithValue(
            _RepoControlado(
              () async => ConsultaDisponible(
                barrios: <BarrioConsultado>[
                  BarriosFixture.consultar(BarriosFixture.jipiro),
                ],
                origen: OrigenDato.servidor,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(catalogoBarriosControllerProvider.future);
      await Future<void>.delayed(Duration.zero);

      final EstadoBarrioActivo estado =
          await container.read(barrioActivoControllerProvider.future);
      expect(estado, isA<BarrioYaNoVigente>());
      expect(store.llamadasBorrar, 0);
      expect(store.preferencia?.barrioId, 'barrio-retirado');

      await container
          .read(barrioActivoControllerProvider.notifier)
          .seleccionarBarrio(BarriosFixture.consultar(BarriosFixture.jipiro));
      expect(store.preferencia?.barrioId, 'jipiro');
    });

    test(
        'resuelve BarrioNoVerificable ante CatalogoVacio, SinConexionSinDatos y Error',
        () async {
      for (final EstadoConsultaBarrio fallo in <EstadoConsultaBarrio>[
        const ConsultaCatalogoVacio(origen: OrigenDato.servidor),
        const ConsultaSinConexionSinDatos(),
        const ConsultaError(tipo: TipoError.servicio),
      ]) {
        final _StoreMemoria store = _StoreMemoria(
          PreferenciaBarrioUsuario(
            barrioId: 'san-sebastian',
            nombreRespaldo: 'San Sebastián',
            seleccionadoEl: BarriosFixture.fechaReferencia,
          ),
        );
        final ProviderContainer container = ProviderContainer(
          overrides: <Override>[
            preferenciaBarrioStoreProvider.overrideWithValue(store),
            catalogoBarriosRepositoryProvider.overrideWithValue(
              _RepoControlado(() async => fallo),
            ),
          ],
        );

        await container.read(catalogoBarriosControllerProvider.future);
        await Future<void>.delayed(Duration.zero);

        final EstadoBarrioActivo estado =
            await container.read(barrioActivoControllerProvider.future);
        expect(estado, isA<BarrioNoVerificable>());
        expect(store.llamadasBorrar, 0);
        container.dispose();
      }
    });
  });
}
