import 'anticipacion_recordatorio.dart';

enum EstadoConfiguracionLocal {
  sinConfigurar('sin_configurar'),
  activo('activo'),
  pausado('pausado');

  const EstadoConfiguracionLocal(this.claveSerializada);

  final String claveSerializada;

  static EstadoConfiguracionLocal? desdeClave(String? clave) {
    for (final EstadoConfiguracionLocal valor in values) {
      if (valor.claveSerializada == clave) {
        return valor;
      }
    }
    return null;
  }
}

class ConfiguracionRecordatorios {
  const ConfiguracionRecordatorios({
    required this.estado,
    required this.anticipacion,
    required this.barrioIdVinculado,
    required this.actualizadoEl,
    required this.permisoSolicitadoPreviamente,
  });

  factory ConfiguracionRecordatorios.inicial({required DateTime ahoraUtc}) {
    return ConfiguracionRecordatorios(
      estado: EstadoConfiguracionLocal.sinConfigurar,
      anticipacion: AnticipacionRecordatorio.min30,
      barrioIdVinculado: null,
      actualizadoEl: ahoraUtc.toUtc(),
      permisoSolicitadoPreviamente: false,
    );
  }

  final EstadoConfiguracionLocal estado;
  final AnticipacionRecordatorio anticipacion;
  final String? barrioIdVinculado;
  final DateTime actualizadoEl;
  final bool permisoSolicitadoPreviamente;

  ConfiguracionRecordatorios copyWith({
    EstadoConfiguracionLocal? estado,
    AnticipacionRecordatorio? anticipacion,
    String? barrioIdVinculado,
    bool limpiarBarrio = false,
    DateTime? actualizadoEl,
    bool? permisoSolicitadoPreviamente,
  }) {
    return ConfiguracionRecordatorios(
      estado: estado ?? this.estado,
      anticipacion: anticipacion ?? this.anticipacion,
      barrioIdVinculado:
          limpiarBarrio ? null : (barrioIdVinculado ?? this.barrioIdVinculado),
      actualizadoEl: actualizadoEl ?? this.actualizadoEl,
      permisoSolicitadoPreviamente:
          permisoSolicitadoPreviamente ?? this.permisoSolicitadoPreviamente,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ConfiguracionRecordatorios &&
        other.estado == estado &&
        other.anticipacion == anticipacion &&
        other.barrioIdVinculado == barrioIdVinculado &&
        other.actualizadoEl == actualizadoEl &&
        other.permisoSolicitadoPreviamente == permisoSolicitadoPreviamente;
  }

  @override
  int get hashCode => Object.hash(
        estado,
        anticipacion,
        barrioIdVinculado,
        actualizadoEl,
        permisoSolicitadoPreviamente,
      );
}
