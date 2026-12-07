import '../../barrios/domain/barrio_consultado.dart';
import '../../barrios/domain/estado_consulta_barrio.dart';
import '../../horarios/domain/horario_consultado.dart';
import 'anticipacion_recordatorio.dart';
import 'estado_permiso_notificacion.dart';
import 'turno_programable.dart';

enum MotivoSinBarrio {
  sinSeleccion,
  yaNoVigente,
  noVerificable,
}

enum MotivoSinHorariosProgramables {
  sinCalendarioPublicado,
  barrioNoConfirmado,
  barrioIncompleto,
  horarioNoConfirmado,
  horarioIncompleto,
  sinTurnosConVentana,
  sinConexionSinDatos,
  errorConsultaHorario,
}

enum TipoOperacionRecordatorio {
  programar,
  reprogramar,
  pausar,
  cancelar,
}

sealed class EstadoRecordatorios {
  const EstadoRecordatorios();
}

final class RecordatoriosCargando extends EstadoRecordatorios {
  const RecordatoriosCargando({this.mensaje});

  final String? mensaje;
}

final class RecordatoriosSinBarrioActivo extends EstadoRecordatorios {
  const RecordatoriosSinBarrioActivo({
    required this.motivo,
    this.nombreRespaldo,
  });

  final MotivoSinBarrio motivo;
  final String? nombreRespaldo;
}

final class RecordatoriosSinHorariosProgramables extends EstadoRecordatorios {
  const RecordatoriosSinHorariosProgramables({
    required this.barrio,
    required this.motivo,
    this.tipoError,
    this.fuente,
    this.actualizadoEl,
  });

  final BarrioConsultado barrio;
  final MotivoSinHorariosProgramables motivo;
  final TipoError? tipoError;
  final String? fuente;
  final DateTime? actualizadoEl;
}

final class RecordatoriosPermisoNoConcedido extends EstadoRecordatorios {
  const RecordatoriosPermisoNoConcedido({
    required this.barrio,
    required this.horario,
    required this.permiso,
    required this.anticipacion,
    required this.avisosVisuales,
    required this.advertencia,
  });

  final BarrioConsultado barrio;
  final HorarioConsultado horario;
  final EstadoPermisoNotificacion permiso;
  final AnticipacionRecordatorio anticipacion;
  final List<TurnoProgramable> avisosVisuales;
  final AdvertenciaDatosRecordatorio advertencia;
}

final class RecordatoriosSinConfigurar extends EstadoRecordatorios {
  const RecordatoriosSinConfigurar({
    required this.barrio,
    required this.horario,
    required this.anticipacionSugerida,
    required this.avisosPreview,
    required this.advertencia,
  });

  final BarrioConsultado barrio;
  final HorarioConsultado horario;
  final AnticipacionRecordatorio anticipacionSugerida;
  final List<TurnoProgramable> avisosPreview;
  final AdvertenciaDatosRecordatorio advertencia;
}

final class RecordatoriosActivos extends EstadoRecordatorios {
  const RecordatoriosActivos({
    required this.barrio,
    required this.horario,
    required this.anticipacion,
    required this.avisosProgramados,
    required this.proximoAviso,
    required this.advertencia,
    this.avisoReconciliacion,
  });

  final BarrioConsultado barrio;
  final HorarioConsultado horario;
  final AnticipacionRecordatorio anticipacion;
  final List<TurnoProgramable> avisosProgramados;
  final TurnoProgramable proximoAviso;
  final AdvertenciaDatosRecordatorio advertencia;
  final String? avisoReconciliacion;
}

final class RecordatoriosPausados extends EstadoRecordatorios {
  const RecordatoriosPausados({
    required this.barrio,
    required this.horario,
    required this.anticipacion,
    required this.avisosPreview,
    required this.advertencia,
    this.avisoReconciliacion,
  });

  final BarrioConsultado barrio;
  final HorarioConsultado horario;
  final AnticipacionRecordatorio anticipacion;
  final List<TurnoProgramable> avisosPreview;
  final AdvertenciaDatosRecordatorio advertencia;
  final String? avisoReconciliacion;
}

final class RecordatoriosErrorDispositivo extends EstadoRecordatorios {
  const RecordatoriosErrorDispositivo({
    required this.operacion,
    required this.detalle,
    required this.anticipacion,
    this.barrio,
    this.horario,
    this.advertencia,
  });

  final TipoOperacionRecordatorio operacion;
  final String detalle;
  final AnticipacionRecordatorio anticipacion;
  final BarrioConsultado? barrio;
  final HorarioConsultado? horario;
  final AdvertenciaDatosRecordatorio? advertencia;
}
