import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/guia_residuos/data/guia_firestore_mapper.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/guia_funda.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/residuo_clasificado.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GuiaFirestoreMapper.categoriaDesdeMapa', () {
    test('parsea categoría válida con Timestamp, listas y orden', () {
      final GuiaFunda? cat = GuiaFirestoreMapper.categoriaDesdeMapa(
        id: ' verde ',
        datos: <String, dynamic>{
          'nombreFunda': ' Funda verde (orgánicos) ',
          'claveColorFunda': 'verde',
          'esManejoEspecial': false,
          'orden': 1,
          'resumen': 'Residuos de cocina',
          'residuosIncluidos': <Object?>[' Cáscaras ', '', null, 'Hojas'],
          'residuosExcluidos': <Object?>['Plásticos'],
          'indicaciones': 'Escurrir líquidos.',
          'estadoConfirmacion': 'confirmado',
          'fuente': 'Municipio de Loja',
          'actualizadoEl': Timestamp.fromDate(DateTime.utc(2026, 11, 20, 12)),
          'activo': true,
        },
      );

      expect(cat, isNotNull);
      expect(cat!.id, 'verde');
      expect(cat.nombreFunda, 'Funda verde (orgánicos)');
      expect(cat.claveColorFunda, 'verde');
      expect(cat.esManejoEspecial, isFalse);
      expect(cat.orden, 1);
      expect(cat.residuosIncluidos, <String>['Cáscaras', 'Hojas']);
      expect(cat.residuosExcluidos, <String>['Plásticos']);
      expect(cat.estadoConfirmacion, EstadoConfirmacion.confirmado);
      expect(cat.actualizadoEl, DateTime.utc(2026, 11, 20, 12));
      expect(cat.activo, isTrue);
    });

    test('descarta categoría sin id o sin nombreFunda', () {
      expect(
        GuiaFirestoreMapper.categoriaDesdeMapa(
          id: '',
          datos: <String, dynamic>{'nombreFunda': 'Funda verde'},
        ),
        isNull,
      );
      expect(
        GuiaFirestoreMapper.categoriaDesdeMapa(
          id: 'verde',
          datos: <String, dynamic>{'nombreFunda': '   '},
        ),
        isNull,
      );
    });

    test('mapea confirmación desconocida a noConfirmado y respeta activo false',
        () {
      final GuiaFunda? cat = GuiaFirestoreMapper.categoriaDesdeMapa(
        id: 'blanca',
        datos: <String, dynamic>{
          'nombreFunda': 'Funda blanca',
          'estadoConfirmacion': 'borrador',
          'activo': false,
        },
      );

      expect(cat, isNotNull);
      expect(cat!.estadoConfirmacion, EstadoConfirmacion.noConfirmado);
      expect(cat.activo, isFalse);
    });
  });

  group('GuiaFirestoreMapper.residuoDesdeMapa', () {
    test('parsea ítem válido y limpia palabrasClave', () {
      final ResiduoClasificado? item = GuiaFirestoreMapper.residuoDesdeMapa(
        id: 'pilas',
        datos: <String, dynamic>{
          'nombre': ' Pilas usadas ',
          'palabrasClave': <Object?>[' bateria ', '', null, 'pila'],
          'disposicion': 'manejo_especial',
          'nota': 'Entregar en punto autorizado.',
          'estadoConfirmacion': 'confirmado',
          'fuente': 'Municipio de Loja',
          'actualizadoEl': '2026-11-20T12:00:00Z',
          'activo': true,
        },
      );

      expect(item, isNotNull);
      expect(item!.nombre, 'Pilas usadas');
      expect(item.palabrasClave, <String>['bateria', 'pila']);
      expect(item.disposicion, DisposicionResiduo.manejoEspecial);
      expect(item.estadoConfirmacion, EstadoConfirmacion.confirmado);
      expect(item.actualizadoEl, DateTime.utc(2026, 11, 20, 12));
    });

    test('mapea disposicion desconocida a sinClasificacionConfirmada', () {
      final ResiduoClasificado? item = GuiaFirestoreMapper.residuoDesdeMapa(
        id: 'desconocido',
        datos: <String, dynamic>{
          'nombre': 'Residuo nuevo',
          'disposicion': 'valor_desconocido',
          'estadoConfirmacion': 'no_confirmado',
          'activo': true,
        },
      );

      expect(item, isNotNull);
      expect(
        item!.disposicion,
        DisposicionResiduo.sinClasificacionConfirmada,
      );
      expect(item.estadoConfirmacion, EstadoConfirmacion.noConfirmado);
    });

    test('descarta residuo sin nombre', () {
      expect(
        GuiaFirestoreMapper.residuoDesdeMapa(
          id: 'sin-nombre',
          datos: <String, dynamic>{'activo': true},
        ),
        isNull,
      );
    });
  });
}
