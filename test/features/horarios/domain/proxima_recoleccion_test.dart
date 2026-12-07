import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/horarios/domain/hora_minuto.dart';
import 'package:ecoruta_loja/features/horarios/domain/proxima_recoleccion.dart';
import 'package:ecoruta_loja/features/horarios/domain/turno_recoleccion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calcularProximaRecoleccion (ECT UTC-5)', () {
    const List<TurnoRecoleccion> turnos = <TurnoRecoleccion>[
      TurnoRecoleccion(
        diaSemana: 1, // Lunes
        horaInicioEstimada: HoraMinuto(hora: 7, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 9, minuto: 0),
        nombreFunda: 'Funda verde (orgánicos)',
        claveColorFunda: 'verde',
      ),
      TurnoRecoleccion(
        diaSemana: 5, // Viernes
        horaInicioEstimada: HoraMinuto(hora: 7, minuto: 0),
        horaFinEstimada: HoraMinuto(hora: 9, minuto: 0),
        nombreFunda: 'Funda negra (no aprovechables)',
        claveColorFunda: 'negra',
      ),
    ];

    test('marca Hoy antes de que termine la ventana estimada en hora de Loja',
        () {
      // Viernes 20 nov 2026, 06:30 Loja = 11:30 UTC
      final DateTime viernesManana = DateTime.utc(2026, 11, 20, 11, 30);
      final ProximaRecoleccion? proxima =
          calcularProximaRecoleccion(turnos, viernesManana);

      expect(proxima, isNotNull);
      expect(proxima!.etiquetaDia, TextosEs.hoy);
      expect(proxima.diasRestantes, 0);
      expect(proxima.turno.diaSemana, 5);
    });

    test('avanza al siguiente turno y marca concluidoHoy cuando pasó horaFin',
        () {
      // Viernes 20 nov 2026, 09:05 Loja = 14:05 UTC
      final DateTime viernesDespues = DateTime.utc(2026, 11, 20, 14, 5);
      final ProximaRecoleccion? proxima =
          calcularProximaRecoleccion(turnos, viernesDespues);
      final List<TurnoConEstado> lista =
          construirTurnosConEstado(turnos, viernesDespues);

      expect(proxima, isNotNull);
      expect(proxima!.etiquetaDia, 'Próximo lunes');
      expect(proxima.diasRestantes, 3);
      expect(proxima.turno.diaSemana, 1);

      final TurnoConEstado viernesEstado =
          lista.firstWhere((TurnoConEstado t) => t.turno.diaSemana == 5);
      expect(viernesEstado.esHoy, isTrue);
      expect(viernesEstado.concluidoHoy, isTrue);
    });

    test(
        'detecta Mañana usando hora oficial de Loja aunque UTC sea el día siguiente',
        () {
      // Jueves 19 nov 2026, 20:00 Loja = Viernes 20 nov 01:00 UTC
      final DateTime juevesNocheLoja = DateTime.utc(2026, 11, 20, 1, 0);
      final ProximaRecoleccion? proxima =
          calcularProximaRecoleccion(turnos, juevesNocheLoja);

      expect(proxima, isNotNull);
      expect(proxima!.etiquetaDia, TextosEs.manana);
      expect(proxima.diasRestantes, 1);
      expect(proxima.turno.diaSemana, 5);
    });

    test('mantiene Hoy todo el día si el turno no tiene hora estimada', () {
      const List<TurnoRecoleccion> sinHora = <TurnoRecoleccion>[
        TurnoRecoleccion(
          diaSemana: 5,
          nombreFunda: 'Funda verde (orgánicos)',
          claveColorFunda: 'verde',
        ),
        TurnoRecoleccion(
          diaSemana: 1,
          nombreFunda: 'Funda negra',
          claveColorFunda: 'negra',
        ),
      ];
      // Viernes 20 nov 2026, 23:30 Loja = Sábado 21 nov 04:30 UTC
      final DateTime viernesCasiMedianoche = DateTime.utc(2026, 11, 21, 4, 30);
      final ProximaRecoleccion? proxima =
          calcularProximaRecoleccion(sinHora, viernesCasiMedianoche);

      expect(proxima, isNotNull);
      expect(proxima!.etiquetaDia, TextosEs.hoy);
      expect(proxima.turno.diaSemana, 5);
    });

    test('elige el primer turno aún vigente cuando hay varios el mismo día',
        () {
      const List<TurnoRecoleccion> dobleTurno = <TurnoRecoleccion>[
        TurnoRecoleccion(
          diaSemana: 5,
          horaInicioEstimada: HoraMinuto(hora: 7, minuto: 0),
          horaFinEstimada: HoraMinuto(hora: 9, minuto: 0),
          nombreFunda: 'Funda verde',
          claveColorFunda: 'verde',
        ),
        TurnoRecoleccion(
          diaSemana: 5,
          horaInicioEstimada: HoraMinuto(hora: 14, minuto: 0),
          horaFinEstimada: HoraMinuto(hora: 16, minuto: 0),
          nombreFunda: 'Funda azul',
          claveColorFunda: 'azul',
        ),
      ];
      // Viernes 11:00 Loja = 16:00 UTC
      final DateTime viernesMediodia = DateTime.utc(2026, 11, 20, 16, 0);
      final ProximaRecoleccion? proxima =
          calcularProximaRecoleccion(dobleTurno, viernesMediodia);

      expect(proxima, isNotNull);
      expect(proxima!.etiquetaDia, TextosEs.hoy);
      expect(proxima.turno.nombreFunda, 'Funda azul');
    });

    test('calcula próxima recolección en menos de 5 ms', () {
      final DateTime referencia = DateTime.utc(2026, 11, 20, 11, 30);
      final Stopwatch sw = Stopwatch()..start();
      for (int i = 0; i < 50; i++) {
        calcularProximaRecoleccion(turnos, referencia);
      }
      sw.stop();
      expect(sw.elapsedMilliseconds, lessThan(50));
    });
  });
}
