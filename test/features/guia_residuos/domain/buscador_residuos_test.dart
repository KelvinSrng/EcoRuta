import 'package:ecoruta_loja/features/guia_residuos/domain/buscador_residuos.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/residuo_clasificado.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/guia_residuos_fixture.dart';

void main() {
  group('BuscadorResiduos', () {
    final List<ResiduoConsultado> catalogo = <ResiduoConsultado>[
      GuiaResiduosFixture.consultarResiduo(GuiaResiduosFixture.botellaPlastica),
      GuiaResiduosFixture.consultarResiduo(GuiaResiduosFixture.cascaras),
      GuiaResiduosFixture.consultarResiduo(GuiaResiduosFixture.cartonLimpio),
      GuiaResiduosFixture.consultarResiduo(GuiaResiduosFixture.cartonConGrasa),
      GuiaResiduosFixture.consultarResiduo(GuiaResiduosFixture.pilas),
      GuiaResiduosFixture.consultarResiduo(
        GuiaResiduosFixture.capsulasNoConfirmado,
      ),
    ];

    test('normaliza mayúsculas, tildes y espacios sobrantes', () {
      final List<ResiduoConsultado> res =
          BuscadorResiduos.filtrar(catalogo, '  CASCARAS ');

      expect(res.length, 1);
      expect(res.first.residuo.id, 'cascaras-fruta');
    });

    test('encuentra coincidencias multipalabra y distingue limpio vs con grasa',
        () {
      final List<ResiduoConsultado> ambos =
          BuscadorResiduos.filtrar(catalogo, 'carton');
      expect(ambos.length, 2);

      final List<ResiduoConsultado> soloGrasa =
          BuscadorResiduos.filtrar(catalogo, 'carton grasa');
      expect(soloGrasa.length, 1);
      expect(soloGrasa.first.residuo.id, 'carton-con-grasa');
      expect(soloGrasa.first.nombreFundaEfectiva,
          'Funda negra (no aprovechables)');
    });

    test('ordena coincidencias iniciales primero y luego alfabéticamente', () {
      final List<ResiduoConsultado> res =
          BuscadorResiduos.filtrar(catalogo, 'botella');
      expect(res.first.residuo.id, 'botella-plastica');

      final List<ResiduoConsultado> todos =
          BuscadorResiduos.filtrar(catalogo, '   ');
      expect(todos.length, catalogo.length);
      expect(todos.first.residuo.nombre, 'Botella plástica (PET)');
    });

    test('devuelve lista vacía cuando no existe coincidencia registrada', () {
      final List<ResiduoConsultado> vacio =
          BuscadorResiduos.filtrar(catalogo, 'termo roto');
      expect(vacio, isEmpty);
    });
  });
}
