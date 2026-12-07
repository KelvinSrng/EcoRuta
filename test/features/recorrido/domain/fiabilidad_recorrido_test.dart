import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/fiabilidad.dart';
import 'package:ecoruta_loja/features/recorrido/domain/estado_recorrido_oficial.dart';
import 'package:ecoruta_loja/features/recorrido/domain/fiabilidad_recorrido.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/recorrido_fixture.dart';

void main() {
  final DateTime ahoraUtc = RecorridoFixture.fechaReferenciaUtc;

  test('retorna vigente cuando tiene los 4 obligatorios y <= 2 horas', () {
    final EstadoRecorridoOficial registro = EstadoRecorridoOficial(
      barrioId: 'san-sebastian',
      estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
      estadoConfirmacion: EstadoConfirmacion.confirmado,
      fuente: RecorridoFixture.fuenteEjemplo,
      actualizadoEl: ahoraUtc.subtract(const Duration(hours: 2)),
      activo: true,
    );

    expect(evaluarFiabilidadRecorrido(registro, ahoraUtc), Fiabilidad.vigente);
  });

  test('retorna vencido tras superar exactamente 2 horas', () {
    final EstadoRecorridoOficial registro = EstadoRecorridoOficial(
      barrioId: 'san-sebastian',
      estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
      estadoConfirmacion: EstadoConfirmacion.confirmado,
      fuente: RecorridoFixture.fuenteEjemplo,
      actualizadoEl: ahoraUtc.subtract(const Duration(hours: 2, seconds: 1)),
      activo: true,
    );

    expect(evaluarFiabilidadRecorrido(registro, ahoraUtc), Fiabilidad.vencido);
  });

  test('validoHasta anterior a 2 horas adelanta el vencimiento', () {
    expect(
      evaluarFiabilidadRecorrido(
        RecorridoFixture.sanSebastianValidoHastaVencido,
        ahoraUtc,
      ),
      Fiabilidad.vencido,
    );
  });

  test('retorna incompleto ante fecha futura mayor a 15 minutos', () {
    final EstadoRecorridoOficial futuroInvalido = EstadoRecorridoOficial(
      barrioId: 'san-sebastian',
      estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
      estadoConfirmacion: EstadoConfirmacion.confirmado,
      fuente: RecorridoFixture.fuenteEjemplo,
      actualizadoEl: ahoraUtc.add(const Duration(minutes: 16)),
      activo: true,
    );

    expect(
      evaluarFiabilidadRecorrido(futuroInvalido, ahoraUtc),
      Fiabilidad.incompleto,
    );
  });

  test('tolera hasta 15 minutos de desfase futuro menor', () {
    final EstadoRecorridoOficial desfaseLeve = EstadoRecorridoOficial(
      barrioId: 'san-sebastian',
      estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
      estadoConfirmacion: EstadoConfirmacion.confirmado,
      fuente: RecorridoFixture.fuenteEjemplo,
      actualizadoEl: ahoraUtc.add(const Duration(minutes: 15)),
      activo: true,
    );

    expect(
      evaluarFiabilidadRecorrido(desfaseLeve, ahoraUtc),
      Fiabilidad.vigente,
    );
  });

  test('retorna incompleto si falta cualquiera de los 4 campos obligatorios',
      () {
    final List<EstadoRecorridoOficial> invalidos = <EstadoRecorridoOficial>[
      EstadoRecorridoOficial(
        barrioId: '   ',
        estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: RecorridoFixture.fuenteEjemplo,
        actualizadoEl: ahoraUtc,
        activo: true,
      ),
      EstadoRecorridoOficial(
        barrioId: 'san-sebastian',
        estadoOperativo: null,
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: RecorridoFixture.fuenteEjemplo,
        actualizadoEl: ahoraUtc,
        activo: true,
      ),
      EstadoRecorridoOficial(
        barrioId: 'san-sebastian',
        estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: '  ',
        actualizadoEl: ahoraUtc,
        activo: true,
      ),
      const EstadoRecorridoOficial(
        barrioId: 'san-sebastian',
        estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: RecorridoFixture.fuenteEjemplo,
        actualizadoEl: null,
        activo: true,
      ),
    ];

    for (final EstadoRecorridoOficial caso in invalidos) {
      expect(evaluarFiabilidadRecorrido(caso, ahoraUtc), Fiabilidad.incompleto);
    }
  });

  test('campos opcionales ausentes no degradan un reporte confirmado vigente',
      () {
    final EstadoRecorridoOficial minimoValido = EstadoRecorridoOficial(
      barrioId: 'san-sebastian',
      estadoOperativo: EstadoOperativoRecorrido.completado,
      estadoConfirmacion: EstadoConfirmacion.confirmado,
      fuente: RecorridoFixture.fuenteEjemplo,
      actualizadoEl: ahoraUtc.subtract(const Duration(minutes: 5)),
      activo: true,
    );

    expect(
      evaluarFiabilidadRecorrido(minimoValido, ahoraUtc),
      Fiabilidad.vigente,
    );
  });

  test('retorna noConfirmado cuando estadoConfirmacion no es confirmado', () {
    expect(
      evaluarFiabilidadRecorrido(
        RecorridoFixture.motupeNoConfirmado,
        ahoraUtc,
      ),
      Fiabilidad.noConfirmado,
    );
  });
}
