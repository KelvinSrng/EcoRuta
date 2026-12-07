import 'package:ecoruta_loja/core/fecha/formato_fecha.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatearFechaHoraLojaEs convierte UTC a hora oficial de Loja (UTC-5)',
      () {
    final DateTime instanteUtc = DateTime.utc(2026, 12, 4, 2, 15);

    expect(
      formatearFechaHoraLojaEs(instanteUtc),
      '3 de diciembre de 2026, 21:15 (hora de Loja)',
    );
  });

  test('formatearFechaHoraLojaEs rellena ceros en horas y minutos', () {
    final DateTime instanteUtc = DateTime.utc(2026, 12, 3, 12, 5);

    expect(
      formatearFechaHoraLojaEs(instanteUtc),
      '3 de diciembre de 2026, 07:05 (hora de Loja)',
    );
  });
}
