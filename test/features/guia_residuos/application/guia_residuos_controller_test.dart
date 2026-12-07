import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/guia_residuos/application/guia_residuos_controller.dart';
import 'package:ecoruta_loja/features/guia_residuos/application/providers.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/estado_guia_residuos.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/guia_residuos_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/guia_residuos_fixture.dart';

class _RepoSecuencialGuia implements GuiaResiduosRepository {
  _RepoSecuencialGuia(this._estados);
  final List<EstadoGuiaResiduos> _estados;
  int _indice = 0;

  @override
  Future<EstadoGuiaResiduos> consultarGuia() async {
    final EstadoGuiaResiduos actual =
        _estados[_indice < _estados.length ? _indice : _estados.length - 1];
    _indice++;
    return actual;
  }
}

void main() {
  group('GuiaResiduosController', () {
    test('carga la guía oficial y permite reintentar ante fallo previo',
        () async {
      final _RepoSecuencialGuia repo = _RepoSecuencialGuia(<EstadoGuiaResiduos>[
        const GuiaError(tipo: TipoError.tiempoAgotado),
        GuiaDisponible(guia: GuiaResiduosFixture.guiaCompleta()),
      ]);

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          guiaResiduosRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      container.listen(guiaResiduosControllerProvider, (_, __) {});

      final EstadoGuiaResiduos inicial =
          await container.read(guiaResiduosControllerProvider.future);
      expect(inicial, isA<GuiaError>());

      await container
          .read(guiaResiduosControllerProvider.notifier)
          .reintentar();

      final EstadoGuiaResiduos recargado =
          await container.read(guiaResiduosControllerProvider.future);
      expect(recargado, isA<GuiaDisponible>());
      expect((recargado as GuiaDisponible).guia.categorias.length, 4);
    });

    test('expone GuiaCatalogoVacio cuando no hay registros publicados',
        () async {
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          guiaResiduosRepositoryProvider.overrideWithValue(
            _RepoSecuencialGuia(
              const <EstadoGuiaResiduos>[
                GuiaCatalogoVacio(origen: OrigenDato.servidor),
              ],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(guiaResiduosControllerProvider, (_, __) {});
      final EstadoGuiaResiduos estado =
          await container.read(guiaResiduosControllerProvider.future);
      expect(estado, isA<GuiaCatalogoVacio>());
    });

    test(
        'filtra residuos en vivo sin conexión usando datos cargados y limpia búsqueda',
        () async {
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          guiaResiduosRepositoryProvider.overrideWithValue(
            _RepoSecuencialGuia(<EstadoGuiaResiduos>[
              GuiaDisponible(
                guia: GuiaResiduosFixture.guiaCompleta(
                  origen: OrigenDato.cache,
                ),
              ),
            ]),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(guiaResiduosControllerProvider, (_, __) {});
      await container.read(guiaResiduosControllerProvider.future);

      container
          .read(busquedaResiduoProvider.notifier)
          .actualizar('  CASCARAS ');
      expect(container.read(residuosFiltradosProvider).length, 1);
      expect(
        container.read(residuosFiltradosProvider).first.residuo.id,
        'cascaras-fruta',
      );

      container.read(busquedaResiduoProvider.notifier).limpiar();
      expect(container.read(residuosFiltradosProvider).length, 6);
    });
  });
}
