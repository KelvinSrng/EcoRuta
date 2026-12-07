import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoruta_loja/features/barrios/data/barrio_firestore_mapper.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BarrioFirestoreMapper', () {
    test('mapea un documento completo y confirmado', () {
      final DateTime fecha = DateTime.utc(2026, 11, 10, 12);
      final Barrio? barrio = BarrioFirestoreMapper.desdeMapa(
        id: 'san-sebastian',
        datos: <String, dynamic>{
          'nombreOficial': 'San Sebastián',
          'parroquia': 'San Sebastián',
          'nombresAlternativos': <Object?>['Barrio San Sebas', '', 123],
          'estadoConfirmacion': 'confirmado',
          'fuente': 'Municipio de Loja',
          'actualizadoEl': Timestamp.fromDate(fecha),
          'activo': true,
        },
      );

      expect(barrio, isNotNull);
      expect(barrio!.id, 'san-sebastian');
      expect(barrio.nombreOficial, 'San Sebastián');
      expect(barrio.parroquia, 'San Sebastián');
      expect(barrio.nombresAlternativos, <String>['Barrio San Sebas']);
      expect(barrio.estadoConfirmacion, EstadoConfirmacion.confirmado);
      expect(barrio.fuente, 'Municipio de Loja');
      expect(barrio.actualizadoEl, fecha);
      expect(barrio.activo, isTrue);
    });

    test('omite parroquia vacía y conserva nulos en fuente/fecha', () {
      final Barrio? barrio = BarrioFirestoreMapper.desdeMapa(
        id: 'la-pradera',
        datos: <String, dynamic>{
          'nombreOficial': 'La Pradera',
          'parroquia': '   ',
          'estadoConfirmacion': 'confirmado',
          'activo': true,
        },
      );

      expect(barrio, isNotNull);
      expect(barrio!.parroquia, isNull);
      expect(barrio.fuente, isNull);
      expect(barrio.actualizadoEl, isNull);
      expect(barrio.nombresAlternativos, isEmpty);
    });

    test('trata estadoConfirmacion desconocido o ausente como noConfirmado',
        () {
      final Barrio? desconocido = BarrioFirestoreMapper.desdeMapa(
        id: 'motupe',
        datos: <String, dynamic>{
          'nombreOficial': 'Motupe',
          'estadoConfirmacion': 'en_revision',
          'activo': true,
        },
      );
      final Barrio? ausente = BarrioFirestoreMapper.desdeMapa(
        id: 'motupe-2',
        datos: <String, dynamic>{
          'nombreOficial': 'Motupe 2',
          'activo': true,
        },
      );

      expect(desconocido?.estadoConfirmacion, EstadoConfirmacion.noConfirmado);
      expect(ausente?.estadoConfirmacion, EstadoConfirmacion.noConfirmado);
    });

    test('descarta documento sin nombreOficial válido', () {
      final Barrio? sinNombre = BarrioFirestoreMapper.desdeMapa(
        id: 'sin-nombre',
        datos: <String, dynamic>{
          'parroquia': 'El Valle',
          'estadoConfirmacion': 'confirmado',
          'activo': true,
        },
      );
      final Barrio? nombreVacio = BarrioFirestoreMapper.desdeMapa(
        id: 'vacio',
        datos: <String, dynamic>{
          'nombreOficial': '   ',
          'activo': true,
        },
      );

      expect(sinNombre, isNull);
      expect(nombreVacio, isNull);
    });
  });
}
