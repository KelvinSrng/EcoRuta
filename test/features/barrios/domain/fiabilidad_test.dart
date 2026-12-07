import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/fiabilidad.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('evaluarFiabilidad', () {
    final DateTime ahora = DateTime.utc(2026, 11, 26, 12);

    test('prioriza incompleto cuando falta fuente, fecha o la fecha es futura',
        () {
      final Barrio sinFuente = Barrio(
        id: 'b1',
        nombreOficial: 'Barrio 1',
        estadoConfirmacion: EstadoConfirmacion.noConfirmado,
        fuente: '  ',
        actualizadoEl: ahora,
        activo: true,
      );
      const Barrio sinFecha = Barrio(
        id: 'b2',
        nombreOficial: 'Barrio 2',
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: null,
        activo: true,
      );
      final Barrio fechaFutura = Barrio(
        id: 'b3',
        nombreOficial: 'Barrio 3',
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: ahora.add(const Duration(days: 2)),
        activo: true,
      );

      expect(evaluarFiabilidad(sinFuente, ahora), Fiabilidad.incompleto);
      expect(evaluarFiabilidad(sinFecha, ahora), Fiabilidad.incompleto);
      expect(evaluarFiabilidad(fechaFutura, ahora), Fiabilidad.incompleto);
    });

    test('evalúa noConfirmado antes que vencido', () {
      final Barrio noConfirmadoAntiguo = Barrio(
        id: 'b4',
        nombreOficial: 'Barrio 4',
        estadoConfirmacion: EstadoConfirmacion.noConfirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: ahora.subtract(const Duration(days: 120)),
        activo: true,
      );

      expect(
        evaluarFiabilidad(noConfirmadoAntiguo, ahora),
        Fiabilidad.noConfirmado,
      );
    });

    test('aplica límite exacto de 90 días para vencido vs vigente', () {
      final Barrio exactamente90 = Barrio(
        id: 'b5',
        nombreOficial: 'Barrio 5',
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: ahora.subtract(const Duration(days: 90)),
        activo: true,
      );
      final Barrio masDe90 = Barrio(
        id: 'b6',
        nombreOficial: 'Barrio 6',
        estadoConfirmacion: EstadoConfirmacion.confirmado,
        fuente: 'Municipio de Loja',
        actualizadoEl: ahora.subtract(const Duration(days: 90, seconds: 1)),
        activo: true,
      );

      expect(evaluarFiabilidad(exactamente90, ahora), Fiabilidad.vigente);
      expect(evaluarFiabilidad(masDe90, ahora), Fiabilidad.vencido);
    });
  });
}
