import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/buscador_barrios.dart';
import 'package:ecoruta_loja/features/barrios/domain/fiabilidad.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/barrios_fixture.dart';

void main() {
  group('BuscadorBarrios', () {
    final List<BarrioConsultado> catalogo = <BarrioConsultado>[
      BarriosFixture.consultar(BarriosFixture.sanSebastian),
      BarriosFixture.consultar(BarriosFixture.jipiro),
      BarriosFixture.consultar(BarriosFixture.laPraderaSinParroquia),
      BarriosFixture.consultar(BarriosFixture.noConfirmado),
    ];

    test('ordena alfabéticamente cuando la consulta está vacía', () {
      final List<BarrioConsultado> resultado =
          BuscadorBarrios.filtrar(catalogo, '   ');

      expect(
        resultado.map((BarrioConsultado b) => b.barrio.nombreOficial).toList(),
        <String>[
          'Jipiro',
          'La Pradera',
          'Motupe Sector Norte',
          'San Sebastián',
        ],
      );
    });

    test('encuentra coincidencias ignorando tildes, mayúsculas y espacios', () {
      final List<BarrioConsultado> resultado =
          BuscadorBarrios.filtrar(catalogo, '  SAN SEBASTIAN ');

      expect(resultado, hasLength(1));
      expect(resultado.first.barrio.nombreOficial, 'San Sebastián');
    });

    test('busca en parroquia y nombres alternativos mostrando nombre oficial',
        () {
      final List<BarrioConsultado> porParroquia =
          BuscadorBarrios.filtrar(catalogo, 'El Valle');
      final List<BarrioConsultado> porAlternativo =
          BuscadorBarrios.filtrar(catalogo, 'San Sebas');

      expect(
        porParroquia.map((BarrioConsultado b) => b.barrio.nombreOficial),
        containsAll(<String>['Jipiro', 'Motupe Sector Norte']),
      );
      expect(porAlternativo, hasLength(1));
      expect(porAlternativo.first.barrio.nombreOficial, 'San Sebastián');
    });

    test('no genera alias ni coincidencias no registradas en la fuente', () {
      final List<BarrioConsultado> resultado =
          BuscadorBarrios.filtrar(catalogo, 'Barrio Inventado');

      expect(resultado, isEmpty);
    });

    test('filtra 500 barrios en menos de 100 ms', () {
      final List<BarrioConsultado> quinientos = List<BarrioConsultado>.generate(
        500,
        (int i) => BarrioConsultado(
          barrio: Barrio(
            id: 'barrio-$i',
            nombreOficial: 'Barrio Número $i',
            parroquia: i.isEven ? 'San Sebastián' : 'El Valle',
            nombresAlternativos: <String>['Sector Alterno $i'],
            estadoConfirmacion: EstadoConfirmacion.confirmado,
            fuente: BarriosFixture.fuenteEjemplo,
            actualizadoEl: BarriosFixture.fechaReferencia,
            activo: true,
          ),
          origen: OrigenDato.servidor,
          fiabilidad: Fiabilidad.vigente,
        ),
      );

      final Stopwatch cronometro = Stopwatch()..start();
      final List<BarrioConsultado> filtrado =
          BuscadorBarrios.filtrar(quinientos, 'Alterno 499');
      cronometro.stop();

      expect(filtrado, hasLength(1));
      expect(cronometro.elapsedMilliseconds, lessThan(100));
    });
  });
}
