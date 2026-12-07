import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/horarios/domain/hora_minuto.dart';
import 'package:ecoruta_loja/features/recorrido/domain/consulta_estado_recorrido.dart';
import 'package:ecoruta_loja/features/recorrido/domain/estado_recorrido_oficial.dart';
import 'package:ecoruta_loja/features/recorrido/domain/fiabilidad_recorrido.dart';

abstract final class RecorridoFixture {
  /// Jueves 3 de diciembre de 2026, 14:30 en Loja (ECT UTC-5) = 19:30 UTC.
  static final DateTime fechaReferenciaUtc = DateTime.utc(2026, 12, 3, 19, 30);

  static const String fuenteEjemplo =
      'Dato de ejemplo - Municipio de Loja (pruebas)';

  static final EstadoRecorridoOficial sanSebastianEnRecorrido =
      EstadoRecorridoOficial(
    barrioId: 'san-sebastian',
    estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: fechaReferenciaUtc.subtract(const Duration(minutes: 20)),
    activo: true,
    tramoActual: 'Av. Universitaria y 10 de Agosto',
    nombreFunda: 'Funda verde (orgánicos)',
    claveColorFunda: 'verde',
    estimacionPaso: const EstimacionPasoCamion(
      horaEstimadaInicio: HoraMinuto(hora: 14, minuto: 40),
      horaEstimadaFin: HoraMinuto(hora: 15, minuto: 10),
      notaReferencial: 'Sujeto a tráfico y clima.',
    ),
  );

  static final EstadoRecorridoOficial jipiroVencido = EstadoRecorridoOficial(
    barrioId: 'jipiro',
    estadoOperativo: EstadoOperativoRecorrido.proximoAIniciar,
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: fechaReferenciaUtc.subtract(
      const Duration(hours: 2, minutes: 5),
    ),
    activo: true,
    tramoActual: 'Parque Jipiro',
    nombreFunda: 'Funda verde (orgánicos)',
    claveColorFunda: 'verde',
  );

  static final EstadoRecorridoOficial sanSebastianValidoHastaVencido =
      EstadoRecorridoOficial(
    barrioId: 'san-sebastian',
    estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: fechaReferenciaUtc.subtract(const Duration(minutes: 45)),
    validoHasta: fechaReferenciaUtc.subtract(const Duration(minutes: 5)),
    activo: true,
  );

  static final EstadoRecorridoOficial motupeNoConfirmado =
      EstadoRecorridoOficial(
    barrioId: 'motupe-norte',
    estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
    estadoConfirmacion: EstadoConfirmacion.noConfirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: fechaReferenciaUtc.subtract(const Duration(minutes: 10)),
    activo: true,
  );

  static const EstadoRecorridoOficial danielAlvarezIncompleto =
      EstadoRecorridoOficial(
    barrioId: 'daniel-alvarez',
    estadoOperativo: EstadoOperativoRecorrido.enRecorrido,
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: null,
    actualizadoEl: null,
    activo: true,
  );

  static final EstadoRecorridoOficial sinSeguimientoPublicadoDoc =
      EstadoRecorridoOficial(
    barrioId: 'la-pradera',
    estadoOperativo: EstadoOperativoRecorrido.sinSeguimientoEnVivo,
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: fechaReferenciaUtc.subtract(const Duration(minutes: 15)),
    activo: true,
  );

  static PublicacionRecorridoVerificada verificar(
    EstadoRecorridoOficial registro, {
    OrigenDato origen = OrigenDato.servidor,
    DateTime? ahoraUtc,
  }) {
    final DateTime referencia = ahoraUtc ?? fechaReferenciaUtc;
    return PublicacionRecorridoVerificada(
      datos: registro,
      origen: origen,
      fiabilidad: evaluarFiabilidadRecorrido(registro, referencia),
    );
  }
}
