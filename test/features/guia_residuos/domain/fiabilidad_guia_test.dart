import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/fiabilidad.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/fiabilidad_guia.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/guia_funda.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/residuo_clasificado.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/guia_residuos_fixture.dart';

void main() {
  final DateTime ahora = DateTime.utc(2026, 11, 20, 12);

  group('evaluarFiabilidadCategoria (umbral 90 días)', () {
    test('prioriza noConfirmado antes que incompleto aunque falten listas', () {
      const GuiaFunda cat = GuiaFunda(
        id: 'piloto',
        nombreFunda: 'Funda piloto',
        estadoConfirmacion: EstadoConfirmacion.noConfirmado,
        activo: true,
      );
      expect(evaluarFiabilidadCategoria(cat, ahora), Fiabilidad.noConfirmado);
    });

    test(
        'marca incompleto si falta fuente, fecha, listas o fecha futura >1 día',
        () {
      expect(
        evaluarFiabilidadCategoria(
          GuiaFunda(
            id: 'sin-fuente',
            nombreFunda: 'Funda',
            residuosIncluidos: const <String>['A'],
            residuosExcluidos: const <String>['B'],
            estadoConfirmacion: EstadoConfirmacion.confirmado,
            actualizadoEl: ahora,
            activo: true,
          ),
          ahora,
        ),
        Fiabilidad.incompleto,
      );

      expect(
        evaluarFiabilidadCategoria(
          GuiaFunda(
            id: 'sin-excluidos',
            nombreFunda: 'Funda',
            residuosIncluidos: const <String>['A'],
            estadoConfirmacion: EstadoConfirmacion.confirmado,
            fuente: 'Municipio',
            actualizadoEl: ahora,
            activo: true,
          ),
          ahora,
        ),
        Fiabilidad.incompleto,
      );

      expect(
        evaluarFiabilidadCategoria(
          GuiaFunda(
            id: 'futura',
            nombreFunda: 'Funda',
            residuosIncluidos: const <String>['A'],
            residuosExcluidos: const <String>['B'],
            estadoConfirmacion: EstadoConfirmacion.confirmado,
            fuente: 'Municipio',
            actualizadoEl: ahora.add(const Duration(days: 2)),
            activo: true,
          ),
          ahora,
        ),
        Fiabilidad.incompleto,
      );
    });

    test(
        'evalúa frontera exacta de 90 días como vigente y >90 días como vencido',
        () {
      final GuiaFunda exacta90 = GuiaFunda(
        id: 'v1',
        nombreFunda: 'Funda',
        residuosIncluidos: const <String>['A'],
        residuosExcluidos: const <String>['B'],
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio',
        actualizadoEl: ahora.subtract(const Duration(days: 90)),
        activo: true,
      );
      expect(evaluarFiabilidadCategoria(exacta90, ahora), Fiabilidad.vigente);

      final GuiaFunda vencida91 = GuiaFunda(
        id: 'v2',
        nombreFunda: 'Funda',
        residuosIncluidos: const <String>['A'],
        residuosExcluidos: const <String>['B'],
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio',
        actualizadoEl: ahora.subtract(const Duration(days: 90, minutes: 1)),
        activo: true,
      );
      expect(evaluarFiabilidadCategoria(vencida91, ahora), Fiabilidad.vencido);
    });
  });

  group('evaluarFiabilidadResiduo', () {
    test(
        'marca noConfirmado si disposición es sinClasificacionConfirmada o categoría vinculada noConfirmado',
        () {
      expect(
        evaluarFiabilidadResiduo(
          GuiaResiduosFixture.capsulasNoConfirmado,
          ahora,
        ),
        Fiabilidad.noConfirmado,
      );

      final ResiduoClasificado vinculadoPendiente = ResiduoClasificado(
        id: 'r1',
        nombre: 'Papel limpio',
        disposicion: DisposicionResiduo.enFunda,
        guiaFundaId: 'blanca-piloto',
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio',
        actualizadoEl: ahora,
        activo: true,
      );
      expect(
        evaluarFiabilidadResiduo(
          vinculadoPendiente,
          ahora,
          categoriaVinculada: GuiaResiduosFixture.blancaNoConfirmada,
        ),
        Fiabilidad.noConfirmado,
      );
    });

    test(
        'marca incompleto si falta fuente/fecha o si enFunda no tiene nombreFunda',
        () {
      expect(
        evaluarFiabilidadResiduo(GuiaResiduosFixture.envaseIncompleto, ahora),
        Fiabilidad.incompleto,
      );
    });

    test('respeta umbral de 90 días para ítems confirmados y manejo especial',
        () {
      expect(
        evaluarFiabilidadResiduo(GuiaResiduosFixture.pilas, ahora),
        Fiabilidad.vigente,
      );
      expect(
        evaluarFiabilidadResiduo(GuiaResiduosFixture.vidrioVencido, ahora),
        Fiabilidad.vencido,
      );
    });
  });
}
