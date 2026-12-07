import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/recorrido/data/recorrido_firestore_mapper.dart';
import 'package:ecoruta_loja/features/recorrido/domain/estado_recorrido_oficial.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mapea publicación completa con Timestamp, tramo, funda y estimación',
      () {
    final DateTime fecha = DateTime.utc(2026, 12, 3, 19, 10);
    final DateTime limite = DateTime.utc(2026, 12, 3, 21, 0);

    final EstadoRecorridoOficial? resultado =
        RecorridoFirestoreMapper.desdeMapa(
      id: 'san-sebastian',
      datos: <String, dynamic>{
        'barrioId': 'san-sebastian',
        'estadoOperativo': 'en_recorrido',
        'estadoConfirmacion': 'confirmado',
        'fuente': 'Municipio de Loja',
        'actualizadoEl': Timestamp.fromDate(fecha),
        'validoHasta': Timestamp.fromDate(limite),
        'activo': true,
        'tramoActual': 'Av. Universitaria',
        'nombreFunda': 'Funda verde (orgánicos)',
        'claveColorFunda': 'verde',
        'horaEstimadaInicio': '14:30',
        'horaEstimadaFin': '15:10',
        'notaEstimacion': 'Aproximado',
      },
    );

    expect(resultado, isNotNull);
    expect(resultado!.barrioId, 'san-sebastian');
    expect(resultado.estadoOperativo, EstadoOperativoRecorrido.enRecorrido);
    expect(resultado.estadoConfirmacion, EstadoConfirmacion.confirmado);
    expect(resultado.fuente, 'Municipio de Loja');
    expect(resultado.actualizadoEl, fecha);
    expect(resultado.validoHasta, limite);
    expect(resultado.tramoActual, 'Av. Universitaria');
    expect(resultado.nombreFunda, 'Funda verde (orgánicos)');
    expect(resultado.claveColorFunda, 'verde');
    expect(resultado.estimacionPaso, isNotNull);
    expect(resultado.estimacionPaso!.horaEstimadaInicio.formatear(), '14:30');
    expect(resultado.estimacionPaso!.horaEstimadaFin?.formatear(), '15:10');
    expect(resultado.estimacionPaso!.notaReferencial, 'Aproximado');
  });

  test(
      'descarta estimación mal formada o invertida sin invalidar reporte válido',
      () {
    final EstadoRecorridoOficial? resultado =
        RecorridoFirestoreMapper.desdeMapa(
      id: 'san-sebastian',
      datos: <String, dynamic>{
        'barrioId': 'san-sebastian',
        'estadoOperativo': 'proximo_a_iniciar',
        'estadoConfirmacion': 'confirmado',
        'fuente': 'Municipio de Loja',
        'actualizadoEl': '2026-12-03T19:00:00Z',
        'activo': true,
        'horaEstimadaInicio': '16:00',
        'horaEstimadaFin': '15:00',
      },
    );

    expect(resultado, isNotNull);
    expect(
        resultado!.estadoOperativo, EstadoOperativoRecorrido.proximoAIniciar);
    expect(resultado.estimacionPaso, isNull);
  });

  test('mapea estadoOperativo desconocido a null para marcar incompleto', () {
    final EstadoRecorridoOficial? resultado =
        RecorridoFirestoreMapper.desdeMapa(
      id: 'san-sebastian',
      datos: <String, dynamic>{
        'barrioId': 'san-sebastian',
        'estadoOperativo': 'inventado_no_oficial',
        'estadoConfirmacion': 'confirmado',
        'fuente': 'Municipio de Loja',
        'actualizadoEl': '2026-12-03T19:00:00Z',
        'activo': true,
      },
    );

    expect(resultado, isNotNull);
    expect(resultado!.estadoOperativo, isNull);
  });

  test('mapea sin_seguimiento_en_vivo correctamente', () {
    final EstadoRecorridoOficial? resultado =
        RecorridoFirestoreMapper.desdeMapa(
      id: 'la-pradera',
      datos: <String, dynamic>{
        'barrioId': 'la-pradera',
        'estadoOperativo': 'sin_seguimiento_en_vivo',
        'estadoConfirmacion': 'confirmado',
        'fuente': 'Municipio de Loja',
        'actualizadoEl': '2026-12-03T19:00:00Z',
        'activo': true,
      },
    );

    expect(
      resultado?.estadoOperativo,
      EstadoOperativoRecorrido.sinSeguimientoEnVivo,
    );
  });
}
