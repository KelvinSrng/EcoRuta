import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/horarios/data/horario_firestore_mapper.dart';
import 'package:ecoruta_loja/features/horarios/domain/hora_minuto.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HorarioFirestoreMapper', () {
    test('mapea documento completo ordenando turnos por día y hora', () {
      final DateTime fecha = DateTime.utc(2026, 11, 18, 12);
      final HorarioBarrio? horario = HorarioFirestoreMapper.desdeMapa(
        id: 'san-sebastian',
        datos: <String, dynamic>{
          'barrioId': 'san-sebastian',
          'turnos': <Map<String, Object?>>[
            <String, Object?>{
              'diaSemana': 5,
              'horaInicio': '07:00',
              'horaFin': '09:00',
              'nombreFunda': 'Funda negra',
              'claveColorFunda': 'NEGRA',
            },
            <String, Object?>{
              'diaSemana': 1,
              'horaInicio': '07:00',
              'horaFin': '09:00',
              'nombreFunda': 'Funda verde',
              'claveColorFunda': 'verde',
              'nota': 'Sacar 15 minutos antes',
            },
          ],
          'estadoConfirmacion': 'confirmado',
          'fuente': 'Municipio de Loja',
          'actualizadoEl': Timestamp.fromDate(fecha),
          'activo': true,
        },
      );

      expect(horario, isNotNull);
      expect(horario!.barrioId, 'san-sebastian');
      expect(horario.estadoConfirmacion, EstadoConfirmacion.confirmado);
      expect(horario.activo, isTrue);
      expect(horario.turnos, hasLength(2));
      expect(horario.turnos.first.diaSemana, 1);
      expect(
        horario.turnos.first.horaInicioEstimada,
        const HoraMinuto(hora: 7, minuto: 0),
      );
      expect(horario.turnos.first.nota, 'Sacar 15 minutos antes');
      expect(horario.turnos.last.claveColorFunda, 'negra');
    });

    test('descarta turnos con diaSemana inválido fuera de 1..7', () {
      final HorarioBarrio? horario = HorarioFirestoreMapper.desdeMapa(
        id: 'jipiro',
        datos: <String, dynamic>{
          'turnos': <Map<String, Object?>>[
            <String, Object?>{'diaSemana': 0, 'nombreFunda': 'Inválido'},
            <String, Object?>{'diaSemana': 8, 'nombreFunda': 'Inválido 2'},
            <String, Object?>{'diaSemana': 2, 'nombreFunda': 'Funda verde'},
          ],
          'activo': true,
        },
      );

      expect(horario, isNotNull);
      expect(horario!.turnos, hasLength(1));
      expect(horario.turnos.first.diaSemana, 2);
    });

    test(
        'descarta ambas horas si falta un extremo o si horaFin < horaInicio (C1)',
        () {
      final HorarioBarrio? horario = HorarioFirestoreMapper.desdeMapa(
        id: 'daniel-alvarez',
        datos: <String, dynamic>{
          'turnos': <Map<String, Object?>>[
            <String, Object?>{
              'diaSemana': 1,
              'horaInicio': '07:00',
              'nombreFunda': 'Solo inicio',
            },
            <String, Object?>{
              'diaSemana': 2,
              'horaInicio': '14:00',
              'horaFin': '12:00',
              'nombreFunda': 'Invertida',
            },
          ],
          'activo': true,
        },
      );

      expect(horario, isNotNull);
      expect(horario!.turnos, hasLength(2));
      expect(horario.turnos[0].tieneVentanaHoraria, isFalse);
      expect(horario.turnos[1].tieneVentanaHoraria, isFalse);
    });

    test(
        'trata estadoConfirmacion desconocido como noConfirmado y respeta activo',
        () {
      final HorarioBarrio? horario = HorarioFirestoreMapper.desdeMapa(
        id: 'motupe',
        datos: <String, dynamic>{
          'estadoConfirmacion': 'en_estudio',
          'turnos': <Object?>[],
          'activo': false,
        },
      );

      expect(horario, isNotNull);
      expect(horario!.estadoConfirmacion, EstadoConfirmacion.noConfirmado);
      expect(horario.activo, isFalse);
    });
  });
}
