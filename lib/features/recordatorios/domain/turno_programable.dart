import '../../horarios/domain/hora_minuto.dart';

class TurnoProgramable {
  const TurnoProgramable({
    required this.notificacionId,
    required this.diaSemanaRecoleccion,
    required this.horaInicioEstimada,
    required this.horaFinEstimada,
    required this.nombreFunda,
    required this.claveColorFunda,
    required this.diaSemanaAviso,
    required this.horaAviso,
    required this.cruzaMedianoche,
    required this.proximoDisparoLoja,
  });

  final int notificacionId;
  final int diaSemanaRecoleccion;
  final HoraMinuto horaInicioEstimada;
  final HoraMinuto horaFinEstimada;
  final String nombreFunda;
  final String? claveColorFunda;
  final int diaSemanaAviso;
  final HoraMinuto horaAviso;
  final bool cruzaMedianoche;

  /// Instante futuro del próximo aviso expresado en hora local de Loja (UTC-5).
  final DateTime proximoDisparoLoja;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is TurnoProgramable &&
        other.notificacionId == notificacionId &&
        other.diaSemanaRecoleccion == diaSemanaRecoleccion &&
        other.horaInicioEstimada == horaInicioEstimada &&
        other.horaFinEstimada == horaFinEstimada &&
        other.nombreFunda == nombreFunda &&
        other.claveColorFunda == claveColorFunda &&
        other.diaSemanaAviso == diaSemanaAviso &&
        other.horaAviso == horaAviso &&
        other.cruzaMedianoche == cruzaMedianoche &&
        other.proximoDisparoLoja == proximoDisparoLoja;
  }

  @override
  int get hashCode => Object.hash(
        notificacionId,
        diaSemanaRecoleccion,
        horaInicioEstimada,
        horaFinEstimada,
        nombreFunda,
        claveColorFunda,
        diaSemanaAviso,
        horaAviso,
        cruzaMedianoche,
        proximoDisparoLoja,
      );
}

class AdvertenciaDatosRecordatorio {
  const AdvertenciaDatosRecordatorio({
    required this.desdeCache,
    required this.horarioVencido,
    required this.barrioVencido,
    required this.cantidadTurnosExcluidos,
    this.fuenteOficial,
    this.actualizadoEl,
  });

  final bool desdeCache;
  final bool horarioVencido;
  final bool barrioVencido;
  final int cantidadTurnosExcluidos;
  final String? fuenteOficial;
  final DateTime? actualizadoEl;

  bool get requiereAdvertencia =>
      desdeCache ||
      horarioVencido ||
      barrioVencido ||
      cantidadTurnosExcluidos > 0;

  bool get tieneDatosEnCacheOVencidos =>
      desdeCache || horarioVencido || barrioVencido;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AdvertenciaDatosRecordatorio &&
        other.desdeCache == desdeCache &&
        other.horarioVencido == horarioVencido &&
        other.barrioVencido == barrioVencido &&
        other.cantidadTurnosExcluidos == cantidadTurnosExcluidos &&
        other.fuenteOficial == fuenteOficial &&
        other.actualizadoEl == actualizadoEl;
  }

  @override
  int get hashCode => Object.hash(
        desdeCache,
        horarioVencido,
        barrioVencido,
        cantidadTurnosExcluidos,
        fuenteOficial,
        actualizadoEl,
      );
}
