import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/fiabilidad.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';

abstract final class BarriosFixture {
  static final DateTime fechaReferencia = DateTime.utc(2026, 11, 20, 12);

  static const String fuenteEjemplo =
      'Dato de ejemplo - Municipio de Loja (pruebas)';

  static final Barrio sanSebastian = Barrio(
    id: 'san-sebastian',
    nombreOficial: 'San Sebastián',
    parroquia: 'San Sebastián',
    nombresAlternativos: const <String>[
      'Barrio San Sebas',
      'La Independencia',
    ],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final Barrio jipiro = Barrio(
    id: 'jipiro',
    nombreOficial: 'Jipiro',
    parroquia: 'El Valle',
    nombresAlternativos: const <String>['Ciudadela Jipiro'],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 10, 12),
    activo: true,
  );

  static final Barrio laPraderaSinParroquia = Barrio(
    id: 'la-pradera',
    nombreOficial: 'La Pradera',
    parroquia: null,
    nombresAlternativos: const <String>[],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 5, 12),
    activo: true,
  );

  static final Barrio vencido = Barrio(
    id: 'barrio-vencido',
    nombreOficial: 'Las Pitas',
    parroquia: 'Sucre',
    nombresAlternativos: const <String>[],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 6, 1, 12),
    activo: true,
  );

  static final Barrio noConfirmado = Barrio(
    id: 'motupe-norte',
    nombreOficial: 'Motupe Sector Norte',
    parroquia: 'El Valle',
    nombresAlternativos: const <String>['Motupe'],
    estadoConfirmacion: EstadoConfirmacion.noConfirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 12, 12),
    activo: true,
  );

  static const Barrio incompleto = Barrio(
    id: 'daniel-alvarez',
    nombreOficial: 'Daniel Álvarez Burneo',
    parroquia: 'Sucre',
    nombresAlternativos: <String>['Daniel Alvarez'],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: null,
    actualizadoEl: null,
    activo: true,
  );

  static BarrioConsultado consultar(
    Barrio barrio, {
    OrigenDato origen = OrigenDato.servidor,
    DateTime? ahora,
  }) {
    return BarrioConsultado(
      barrio: barrio,
      origen: origen,
      fiabilidad: evaluarFiabilidad(barrio, ahora ?? fechaReferencia),
    );
  }
}
