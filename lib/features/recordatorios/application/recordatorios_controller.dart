import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/textos/textos_es.dart';
import '../../barrios/application/barrio_activo_controller.dart';
import '../../barrios/application/catalogo_barrios_controller.dart';
import '../../barrios/application/providers.dart';
import '../../barrios/domain/barrio.dart';
import '../../barrios/domain/barrio_consultado.dart';
import '../../barrios/domain/estado_barrio_activo.dart';
import '../../barrios/domain/estado_consulta_barrio.dart';
import '../../barrios/domain/fiabilidad.dart';
import '../../barrios/domain/origen_dato.dart';
import '../../horarios/application/horario_barrio_controller.dart';
import '../../horarios/domain/estado_horario_barrio.dart';
import '../../horarios/domain/fiabilidad_horario.dart';
import '../../horarios/domain/horario_barrio.dart';
import '../../horarios/domain/horario_consultado.dart';
import '../domain/anticipacion_recordatorio.dart';
import '../domain/calculadora_avisos_recordatorio.dart';
import '../domain/configuracion_recordatorios.dart';
import '../domain/estado_permiso_notificacion.dart';
import '../domain/estado_recordatorios.dart';
import '../domain/gestor_permiso_notificaciones.dart';
import '../domain/preferencia_recordatorios_store.dart';
import '../domain/programador_notificaciones_locales.dart';
import '../domain/turno_programable.dart';
import 'providers.dart';

class RecordatoriosController extends AsyncNotifier<EstadoRecordatorios> {
  Future<void> _colaOperaciones = Future<void>.value();
  String? _ultimaFirmaProgramada;
  final Map<String, HorarioBarrio> _ultimoHorarioVisto =
      <String, HorarioBarrio>{};

  @override
  Future<EstadoRecordatorios> build() async {
    final AsyncValue<EstadoBarrioActivo> activoAsync =
        ref.watch(barrioActivoControllerProvider);
    final AsyncValue<EstadoHorarioBarrio> horarioAsync =
        ref.watch(horarioBarrioControllerProvider);

    return _resolverEstadoDesdeContexto(
      activoAsync: activoAsync,
      horarioAsync: horarioAsync,
    );
  }

  Future<EstadoRecordatorios> _resolverEstadoDesdeContexto({
    required AsyncValue<EstadoBarrioActivo> activoAsync,
    required AsyncValue<EstadoHorarioBarrio> horarioAsync,
    String? avisoReconciliacionExplicito,
  }) async {
    final DateTime ahoraUtc = ref.read(relojProvider).ahora().toUtc();
    final PreferenciaRecordatoriosStore store =
        ref.read(preferenciaRecordatoriosStoreProvider);
    final ConfiguracionRecordatorios config = await store.leer() ??
        ConfiguracionRecordatorios.inicial(ahoraUtc: ahoraUtc);

    if (activoAsync.isLoading && !activoAsync.hasValue) {
      return const RecordatoriosCargando(
        mensaje: TextosEs.recordatoriosCargando,
      );
    }

    if (activoAsync.hasError) {
      return const RecordatoriosSinBarrioActivo(
        motivo: MotivoSinBarrio.noVerificable,
      );
    }

    final EstadoBarrioActivo estadoBarrio =
        activoAsync.valueOrNull ?? const BarrioSinSeleccion();

    switch (estadoBarrio) {
      case BarrioSinSeleccion():
        final EstadoRecordatorios? errorCancelacion =
            await _cancelarSiTeniaActivosPorInvalidez(config, store, ahoraUtc);
        if (errorCancelacion != null) {
          return errorCancelacion;
        }
        return const RecordatoriosSinBarrioActivo(
          motivo: MotivoSinBarrio.sinSeleccion,
        );
      case BarrioResolviendo():
        return const RecordatoriosCargando(
          mensaje: TextosEs.recordatoriosCargando,
        );
      case BarrioYaNoVigente(:final String nombreRespaldo):
        final EstadoRecordatorios? errorCancelacion =
            await _cancelarSiTeniaActivosPorInvalidez(config, store, ahoraUtc);
        if (errorCancelacion != null) {
          return errorCancelacion;
        }
        return RecordatoriosSinBarrioActivo(
          motivo: MotivoSinBarrio.yaNoVigente,
          nombreRespaldo: nombreRespaldo,
        );
      case BarrioNoVerificable(:final String nombreRespaldo):
        // Hallazgo I2: ante error temporal de red no se cancelan alertas confirmadas.
        return RecordatoriosSinBarrioActivo(
          motivo: MotivoSinBarrio.noVerificable,
          nombreRespaldo: nombreRespaldo,
        );
      case BarrioActivo(:final BarrioConsultado barrio):
        return _resolverParaBarrioActivo(
          barrioConsultado: barrio,
          horarioAsync: horarioAsync,
          config: config,
          store: store,
          ahoraUtc: ahoraUtc,
          avisoReconciliacionExplicito: avisoReconciliacionExplicito,
        );
    }
  }

  Future<EstadoRecordatorios?> _cancelarSiTeniaActivosPorInvalidez(
    ConfiguracionRecordatorios config,
    PreferenciaRecordatoriosStore store,
    DateTime ahoraUtc,
  ) async {
    if (config.estado == EstadoConfiguracionLocal.activo) {
      try {
        await ref.read(programadorNotificacionesProvider).cancelarTodas();
        _ultimaFirmaProgramada = null;
      } on ExcepcionProgramacionLocal catch (error) {
        return RecordatoriosErrorDispositivo(
          operacion: TipoOperacionRecordatorio.cancelar,
          detalle: error.mensaje,
          anticipacion: config.anticipacion,
        );
      }
      await store.guardar(
        config.copyWith(
          estado: EstadoConfiguracionLocal.sinConfigurar,
          limpiarBarrio: true,
          actualizadoEl: ahoraUtc,
        ),
      );
    }
    return null;
  }

  Future<EstadoRecordatorios> _resolverParaBarrioActivo({
    required BarrioConsultado barrioConsultado,
    required AsyncValue<EstadoHorarioBarrio> horarioAsync,
    required ConfiguracionRecordatorios config,
    required PreferenciaRecordatoriosStore store,
    required DateTime ahoraUtc,
    String? avisoReconciliacionExplicito,
  }) async {
    final Barrio barrio = barrioConsultado.barrio;

    if (barrioConsultado.fiabilidad == Fiabilidad.noConfirmado) {
      final EstadoRecordatorios? err =
          await _cancelarSiTeniaActivosPorInvalidez(config, store, ahoraUtc);
      if (err != null) {
        return err;
      }
      return RecordatoriosSinHorariosProgramables(
        barrio: barrioConsultado,
        motivo: MotivoSinHorariosProgramables.barrioNoConfirmado,
        fuente: barrio.fuente,
        actualizadoEl: barrio.actualizadoEl,
      );
    }

    if (barrioConsultado.fiabilidad == Fiabilidad.incompleto) {
      final EstadoRecordatorios? err =
          await _cancelarSiTeniaActivosPorInvalidez(config, store, ahoraUtc);
      if (err != null) {
        return err;
      }
      return RecordatoriosSinHorariosProgramables(
        barrio: barrioConsultado,
        motivo: MotivoSinHorariosProgramables.barrioIncompleto,
        fuente: barrio.fuente,
        actualizadoEl: barrio.actualizadoEl,
      );
    }

    if (horarioAsync.isLoading && !horarioAsync.hasValue) {
      return const RecordatoriosCargando(
        mensaje: TextosEs.recordatoriosCargando,
      );
    }

    if (horarioAsync.hasError) {
      return RecordatoriosSinHorariosProgramables(
        barrio: barrioConsultado,
        motivo: MotivoSinHorariosProgramables.errorConsultaHorario,
        tipoError: TipoError.servicio,
      );
    }

    final EstadoHorarioBarrio estadoHorario =
        horarioAsync.valueOrNull ?? const HorarioCargando();

    switch (estadoHorario) {
      case HorarioCargando():
        return const RecordatoriosCargando(
          mensaje: TextosEs.recordatoriosCargando,
        );
      case HorarioSinConexionSinDatos():
        return RecordatoriosSinHorariosProgramables(
          barrio: barrioConsultado,
          motivo: MotivoSinHorariosProgramables.sinConexionSinDatos,
        );
      case HorarioError(:final TipoError tipo):
        return RecordatoriosSinHorariosProgramables(
          barrio: barrioConsultado,
          motivo: MotivoSinHorariosProgramables.errorConsultaHorario,
          tipoError: tipo,
        );
      case HorarioSinPublicar():
        final EstadoRecordatorios? err =
            await _cancelarSiTeniaActivosPorInvalidez(config, store, ahoraUtc);
        if (err != null) {
          return err;
        }
        return RecordatoriosSinHorariosProgramables(
          barrio: barrioConsultado,
          motivo: MotivoSinHorariosProgramables.sinCalendarioPublicado,
        );
      case HorarioDisponible(:final HorarioConsultado horario):
        return _resolverParaHorarioDisponible(
          barrioConsultado: barrioConsultado,
          horarioConsultado: horario,
          config: config,
          store: store,
          ahoraUtc: ahoraUtc,
          avisoReconciliacionExplicito: avisoReconciliacionExplicito,
        );
    }
  }

  Future<EstadoRecordatorios> _resolverParaHorarioDisponible({
    required BarrioConsultado barrioConsultado,
    required HorarioConsultado horarioConsultado,
    required ConfiguracionRecordatorios config,
    required PreferenciaRecordatoriosStore store,
    required DateTime ahoraUtc,
    String? avisoReconciliacionExplicito,
  }) async {
    final Barrio barrio = barrioConsultado.barrio;
    final HorarioBarrio horario = horarioConsultado.horario;

    if (horario.estadoConfirmacion != EstadoConfirmacion.confirmado) {
      final EstadoRecordatorios? err =
          await _cancelarSiTeniaActivosPorInvalidez(config, store, ahoraUtc);
      if (err != null) {
        return err;
      }
      return RecordatoriosSinHorariosProgramables(
        barrio: barrioConsultado,
        motivo: MotivoSinHorariosProgramables.horarioNoConfirmado,
        fuente: horario.fuente,
        actualizadoEl: horario.actualizadoEl,
      );
    }

    final String? fuenteHorario = horario.fuente?.trim();
    final DateTime? fechaHorario = horario.actualizadoEl;
    final bool metadataIncompleta = fuenteHorario == null ||
        fuenteHorario.isEmpty ||
        fechaHorario == null ||
        fechaHorario.toUtc().isAfter(
              ahoraUtc.add(toleranciaFechaFuturaHorario),
            ) ||
        horario.turnos.isEmpty;

    if (metadataIncompleta) {
      final EstadoRecordatorios? err =
          await _cancelarSiTeniaActivosPorInvalidez(config, store, ahoraUtc);
      if (err != null) {
        return err;
      }
      return RecordatoriosSinHorariosProgramables(
        barrio: barrioConsultado,
        motivo: MotivoSinHorariosProgramables.horarioIncompleto,
        fuente: horario.fuente,
        actualizadoEl: horario.actualizadoEl,
      );
    }

    final ResultadoCalculoAvisos calculo =
        CalculadoraAvisosRecordatorio.calcular(
      barrioId: barrio.id,
      turnos: horario.turnos,
      anticipacion: config.anticipacion,
      ahoraUtc: ahoraUtc,
    );

    if (calculo.turnosProgramables.isEmpty) {
      final EstadoRecordatorios? err =
          await _cancelarSiTeniaActivosPorInvalidez(config, store, ahoraUtc);
      if (err != null) {
        return err;
      }
      return RecordatoriosSinHorariosProgramables(
        barrio: barrioConsultado,
        motivo: MotivoSinHorariosProgramables.sinTurnosConVentana,
        fuente: fuenteHorario,
        actualizadoEl: fechaHorario,
      );
    }

    final AdvertenciaDatosRecordatorio advertencia =
        AdvertenciaDatosRecordatorio(
      desdeCache: barrioConsultado.origen == OrigenDato.cache ||
          horarioConsultado.origen == OrigenDato.cache,
      horarioVencido: horarioConsultado.fiabilidad == Fiabilidad.vencido,
      barrioVencido: barrioConsultado.fiabilidad == Fiabilidad.vencido,
      cantidadTurnosExcluidos: calculo.cantidadTurnosExcluidos,
      fuenteOficial: fuenteHorario,
      actualizadoEl: fechaHorario,
    );

    final EstadoPermisoNotificacion permiso =
        await ref.read(gestorPermisoNotificacionesProvider).consultarEstado(
              solicitadoPreviamente: config.permisoSolicitadoPreviamente,
            );

    if (permiso == EstadoPermisoNotificacion.noSoportadoPlataforma) {
      return RecordatoriosPermisoNoConcedido(
        barrio: barrioConsultado,
        horario: horarioConsultado,
        permiso: permiso,
        anticipacion: config.anticipacion,
        avisosVisuales: calculo.turnosProgramables,
        advertencia: advertencia,
      );
    }

    if (config.estado == EstadoConfiguracionLocal.sinConfigurar) {
      if (permiso == EstadoPermisoNotificacion.denegadoPermanentemente ||
          (config.permisoSolicitadoPreviamente &&
              permiso == EstadoPermisoNotificacion.denegado)) {
        return RecordatoriosPermisoNoConcedido(
          barrio: barrioConsultado,
          horario: horarioConsultado,
          permiso: permiso,
          anticipacion: config.anticipacion,
          avisosVisuales: calculo.turnosProgramables,
          advertencia: advertencia,
        );
      }

      return RecordatoriosSinConfigurar(
        barrio: barrioConsultado,
        horario: horarioConsultado,
        anticipacionSugerida: config.anticipacion,
        avisosPreview: calculo.turnosProgramables,
        advertencia: advertencia,
      );
    }

    if (config.estado == EstadoConfiguracionLocal.pausado) {
      String? mensajePausa = avisoReconciliacionExplicito;
      if (config.barrioIdVinculado != barrio.id) {
        config = config.copyWith(
          barrioIdVinculado: barrio.id,
          actualizadoEl: ahoraUtc,
        );
        await store.guardar(config);
        mensajePausa ??= TextosEs.recordatoriosActualizadosBarrio(
          barrio.nombreOficial,
        );
      }
      _ultimoHorarioVisto[barrio.id] = horario;
      return RecordatoriosPausados(
        barrio: barrioConsultado,
        horario: horarioConsultado,
        anticipacion: config.anticipacion,
        avisosPreview: calculo.turnosProgramables,
        advertencia: advertencia,
        avisoReconciliacion: mensajePausa,
      );
    }

    // Estado deseado: activo.
    if (permiso != EstadoPermisoNotificacion.concedido) {
      _ultimaFirmaProgramada = null;
      return RecordatoriosPermisoNoConcedido(
        barrio: barrioConsultado,
        horario: horarioConsultado,
        permiso: permiso,
        anticipacion: config.anticipacion,
        avisosVisuales: calculo.turnosProgramables,
        advertencia: advertencia,
      );
    }

    String? avisoReconciliacion = avisoReconciliacionExplicito;
    final bool cambioBarrio = config.barrioIdVinculado != null &&
        config.barrioIdVinculado != barrio.id;
    final HorarioBarrio? horarioPrevio = _ultimoHorarioVisto[barrio.id];
    final bool cambioHorario =
        horarioPrevio != null && horarioPrevio != horario;

    if (cambioBarrio) {
      avisoReconciliacion ??=
          TextosEs.recordatoriosActualizadosBarrio(barrio.nombreOficial);
      config = config.copyWith(
        barrioIdVinculado: barrio.id,
        actualizadoEl: ahoraUtc,
      );
      await store.guardar(config);
    } else if (cambioHorario) {
      avisoReconciliacion ??= TextosEs.recordatoriosActualizadosHorario;
    }
    _ultimoHorarioVisto[barrio.id] = horario;

    final String firma = _construirFirmaProgramacion(
      barrioId: barrio.id,
      anticipacion: config.anticipacion,
      turnos: calculo.turnosProgramables,
      datosConAdvertencia: advertencia.tieneDatosEnCacheOVencidos,
    );

    if (_ultimaFirmaProgramada != firma) {
      try {
        await _programarLoteConCancelacionPrevia(
          turnos: calculo.turnosProgramables,
          nombreBarrio: barrio.nombreOficial,
          anticipacion: config.anticipacion,
          datosConAdvertencia: advertencia.tieneDatosEnCacheOVencidos,
        );
        _ultimaFirmaProgramada = firma;
      } on ExcepcionPlataformaNoSoportada {
        return RecordatoriosPermisoNoConcedido(
          barrio: barrioConsultado,
          horario: horarioConsultado,
          permiso: EstadoPermisoNotificacion.noSoportadoPlataforma,
          anticipacion: config.anticipacion,
          avisosVisuales: calculo.turnosProgramables,
          advertencia: advertencia,
        );
      } on ExcepcionProgramacionLocal catch (error) {
        return RecordatoriosErrorDispositivo(
          operacion: TipoOperacionRecordatorio.reprogramar,
          detalle: error.mensaje,
          anticipacion: config.anticipacion,
          barrio: barrioConsultado,
          horario: horarioConsultado,
          advertencia: advertencia,
        );
      }
    }

    return RecordatoriosActivos(
      barrio: barrioConsultado,
      horario: horarioConsultado,
      anticipacion: config.anticipacion,
      avisosProgramados: calculo.turnosProgramables,
      proximoAviso: calculo.proximoAviso!,
      advertencia: advertencia,
      avisoReconciliacion: avisoReconciliacion,
    );
  }

  Future<void> seleccionarAnticipacion(
    AnticipacionRecordatorio nuevaAnticipacion,
  ) {
    return _ejecutarEnCola(() async {
      final DateTime ahoraUtc = ref.read(relojProvider).ahora().toUtc();
      final PreferenciaRecordatoriosStore store =
          ref.read(preferenciaRecordatoriosStoreProvider);
      final ConfiguracionRecordatorios actual = await store.leer() ??
          ConfiguracionRecordatorios.inicial(ahoraUtc: ahoraUtc);

      final ConfiguracionRecordatorios actualizada = actual.copyWith(
        anticipacion: nuevaAnticipacion,
        actualizadoEl: ahoraUtc,
      );
      await store.guardar(actualizada);
      _ultimaFirmaProgramada = null;

      await _refrescarEstado();
    });
  }

  Future<void> activarRecordatorios({
    required Future<bool> Function() solicitarExplicacionJustInTime,
  }) {
    return _ejecutarEnCola(() async {
      await _activarOReanudarInterno(
        operacion: TipoOperacionRecordatorio.programar,
        solicitarExplicacionJustInTime: solicitarExplicacionJustInTime,
      );
    });
  }

  Future<void> reanudarRecordatorios({
    required Future<bool> Function() solicitarExplicacionJustInTime,
  }) {
    return _ejecutarEnCola(() async {
      await _activarOReanudarInterno(
        operacion: TipoOperacionRecordatorio.reprogramar,
        solicitarExplicacionJustInTime: solicitarExplicacionJustInTime,
      );
    });
  }

  Future<void> reprogramarRecordatorios({
    Future<bool> Function()? solicitarExplicacionJustInTime,
  }) {
    return _ejecutarEnCola(() async {
      _ultimaFirmaProgramada = null;
      await _activarOReanudarInterno(
        operacion: TipoOperacionRecordatorio.reprogramar,
        solicitarExplicacionJustInTime:
            solicitarExplicacionJustInTime ?? () async => true,
      );
    });
  }

  Future<void> pausarRecordatorios() {
    return _ejecutarEnCola(() async {
      final DateTime ahoraUtc = ref.read(relojProvider).ahora().toUtc();
      final PreferenciaRecordatoriosStore store =
          ref.read(preferenciaRecordatoriosStoreProvider);
      final ConfiguracionRecordatorios actual = await store.leer() ??
          ConfiguracionRecordatorios.inicial(ahoraUtc: ahoraUtc);

      final _ContextoProgramable? contexto =
          _extraerContextoProgramableActual();
      try {
        await ref.read(programadorNotificacionesProvider).cancelarTodas();
        _ultimaFirmaProgramada = null;
      } on ExcepcionProgramacionLocal catch (error) {
        state = AsyncData<EstadoRecordatorios>(
          RecordatoriosErrorDispositivo(
            operacion: TipoOperacionRecordatorio.pausar,
            detalle: error.mensaje,
            anticipacion: actual.anticipacion,
            barrio: contexto?.barrio,
            horario: contexto?.horario,
            advertencia: contexto?.advertencia,
          ),
        );
        return;
      }

      await store.guardar(
        actual.copyWith(
          estado: EstadoConfiguracionLocal.pausado,
          barrioIdVinculado:
              contexto?.barrio.barrio.id ?? actual.barrioIdVinculado,
          actualizadoEl: ahoraUtc,
        ),
      );
      await _refrescarEstado();
    });
  }

  Future<void> cancelarRecordatorios() {
    return _ejecutarEnCola(() async {
      final DateTime ahoraUtc = ref.read(relojProvider).ahora().toUtc();
      final PreferenciaRecordatoriosStore store =
          ref.read(preferenciaRecordatoriosStoreProvider);
      final ConfiguracionRecordatorios actual = await store.leer() ??
          ConfiguracionRecordatorios.inicial(ahoraUtc: ahoraUtc);

      final _ContextoProgramable? contexto =
          _extraerContextoProgramableActual();
      try {
        await ref.read(programadorNotificacionesProvider).cancelarTodas();
        _ultimaFirmaProgramada = null;
      } on ExcepcionProgramacionLocal catch (error) {
        state = AsyncData<EstadoRecordatorios>(
          RecordatoriosErrorDispositivo(
            operacion: TipoOperacionRecordatorio.cancelar,
            detalle: error.mensaje,
            anticipacion: actual.anticipacion,
            barrio: contexto?.barrio,
            horario: contexto?.horario,
            advertencia: contexto?.advertencia,
          ),
        );
        return;
      }

      // Hallazgo U1: conserva permisoSolicitadoPreviamente en estado sinConfigurar.
      await store.guardar(
        actual.copyWith(
          estado: EstadoConfiguracionLocal.sinConfigurar,
          limpiarBarrio: true,
          actualizadoEl: ahoraUtc,
        ),
      );
      await _refrescarEstado();
    });
  }

  Future<void> revalidarEstadoYPermiso() {
    return _ejecutarEnCola(() async {
      _ultimaFirmaProgramada = null;
      await _refrescarEstado();
    });
  }

  Future<bool> abrirAjustesSistema() {
    return ref.read(gestorPermisoNotificacionesProvider).abrirAjustesSistema();
  }

  Future<void> reintentarActualizacionDatos() {
    return _ejecutarEnCola(() async {
      await ref.read(catalogoBarriosControllerProvider.notifier).reintentar();
      await ref.read(horarioBarrioControllerProvider.notifier).reintentar();
      _ultimaFirmaProgramada = null;
      await _refrescarEstado();
    });
  }

  Future<void> _activarOReanudarInterno({
    required TipoOperacionRecordatorio operacion,
    required Future<bool> Function() solicitarExplicacionJustInTime,
  }) async {
    final DateTime ahoraUtc = ref.read(relojProvider).ahora().toUtc();
    final PreferenciaRecordatoriosStore store =
        ref.read(preferenciaRecordatoriosStoreProvider);
    ConfiguracionRecordatorios config = await store.leer() ??
        ConfiguracionRecordatorios.inicial(ahoraUtc: ahoraUtc);

    final _ContextoProgramable? contexto = _extraerContextoProgramableActual();
    if (contexto == null) {
      await _refrescarEstado();
      return;
    }

    final GestorPermisoNotificaciones gestor =
        ref.read(gestorPermisoNotificacionesProvider);
    EstadoPermisoNotificacion permiso = await gestor.consultarEstado(
      solicitadoPreviamente: config.permisoSolicitadoPreviamente,
    );

    if (permiso == EstadoPermisoNotificacion.noSoportadoPlataforma) {
      state = AsyncData<EstadoRecordatorios>(
        RecordatoriosPermisoNoConcedido(
          barrio: contexto.barrio,
          horario: contexto.horario,
          permiso: permiso,
          anticipacion: config.anticipacion,
          avisosVisuales: contexto.calculo.turnosProgramables,
          advertencia: contexto.advertencia,
        ),
      );
      return;
    }

    if (permiso != EstadoPermisoNotificacion.concedido &&
        permiso != EstadoPermisoNotificacion.denegadoPermanentemente) {
      final bool continuar = await solicitarExplicacionJustInTime();
      if (!continuar) {
        return;
      }

      permiso = await gestor.solicitarJustInTime(
        solicitadoPreviamente: config.permisoSolicitadoPreviamente,
      );
      config = config.copyWith(
        permisoSolicitadoPreviamente: true,
        actualizadoEl: ahoraUtc,
      );
      await store.guardar(config);
    }

    if (permiso != EstadoPermisoNotificacion.concedido) {
      state = AsyncData<EstadoRecordatorios>(
        RecordatoriosPermisoNoConcedido(
          barrio: contexto.barrio,
          horario: contexto.horario,
          permiso: permiso,
          anticipacion: config.anticipacion,
          avisosVisuales: contexto.calculo.turnosProgramables,
          advertencia: contexto.advertencia,
        ),
      );
      return;
    }

    try {
      await _programarLoteConCancelacionPrevia(
        turnos: contexto.calculo.turnosProgramables,
        nombreBarrio: contexto.barrio.barrio.nombreOficial,
        anticipacion: config.anticipacion,
        datosConAdvertencia: contexto.advertencia.tieneDatosEnCacheOVencidos,
      );
    } on ExcepcionPlataformaNoSoportada {
      state = AsyncData<EstadoRecordatorios>(
        RecordatoriosPermisoNoConcedido(
          barrio: contexto.barrio,
          horario: contexto.horario,
          permiso: EstadoPermisoNotificacion.noSoportadoPlataforma,
          anticipacion: config.anticipacion,
          avisosVisuales: contexto.calculo.turnosProgramables,
          advertencia: contexto.advertencia,
        ),
      );
      return;
    } on ExcepcionProgramacionLocal catch (error) {
      state = AsyncData<EstadoRecordatorios>(
        RecordatoriosErrorDispositivo(
          operacion: operacion,
          detalle: error.mensaje,
          anticipacion: config.anticipacion,
          barrio: contexto.barrio,
          horario: contexto.horario,
          advertencia: contexto.advertencia,
        ),
      );
      return;
    }

    final ConfiguracionRecordatorios nuevaConfig = config.copyWith(
      estado: EstadoConfiguracionLocal.activo,
      barrioIdVinculado: contexto.barrio.barrio.id,
      actualizadoEl: ahoraUtc,
      permisoSolicitadoPreviamente: true,
    );
    await store.guardar(nuevaConfig);

    _ultimaFirmaProgramada = _construirFirmaProgramacion(
      barrioId: contexto.barrio.barrio.id,
      anticipacion: nuevaConfig.anticipacion,
      turnos: contexto.calculo.turnosProgramables,
      datosConAdvertencia: contexto.advertencia.tieneDatosEnCacheOVencidos,
    );
    _ultimoHorarioVisto[contexto.barrio.barrio.id] = contexto.horario.horario;

    await _refrescarEstado();
  }

  Future<void> _programarLoteConCancelacionPrevia({
    required List<TurnoProgramable> turnos,
    required String nombreBarrio,
    required AnticipacionRecordatorio anticipacion,
    required bool datosConAdvertencia,
  }) async {
    final ProgramadorNotificacionesLocales programador =
        ref.read(programadorNotificacionesProvider);
    await programador.inicializar();
    await programador.cancelarTodas();
    for (final TurnoProgramable turno in turnos) {
      await programador.programarSemanal(
        turno: turno,
        nombreBarrio: nombreBarrio,
        anticipacion: anticipacion,
        datosConAdvertencia: datosConAdvertencia,
      );
    }
  }

  Future<void> _refrescarEstado({String? avisoReconciliacion}) async {
    final EstadoRecordatorios nuevoEstado = await _resolverEstadoDesdeContexto(
      activoAsync: ref.read(barrioActivoControllerProvider),
      horarioAsync: ref.read(horarioBarrioControllerProvider),
      avisoReconciliacionExplicito: avisoReconciliacion,
    );
    state = AsyncData<EstadoRecordatorios>(nuevoEstado);
  }

  Future<void> _ejecutarEnCola(Future<void> Function() tarea) {
    final Future<void> siguiente = _colaOperaciones.then((_) => tarea());
    _colaOperaciones = siguiente.catchError((Object _) {});
    return siguiente;
  }

  _ContextoProgramable? _extraerContextoProgramableActual() {
    final EstadoBarrioActivo? estadoBarrio =
        ref.read(barrioActivoControllerProvider).valueOrNull;
    final EstadoHorarioBarrio? estadoHorario =
        ref.read(horarioBarrioControllerProvider).valueOrNull;

    if (estadoBarrio is! BarrioActivo || estadoHorario is! HorarioDisponible) {
      return null;
    }

    final BarrioConsultado barrio = estadoBarrio.barrio;
    final HorarioConsultado horario = estadoHorario.horario;
    if (barrio.fiabilidad == Fiabilidad.noConfirmado ||
        barrio.fiabilidad == Fiabilidad.incompleto) {
      return null;
    }

    final DateTime ahoraUtc = ref.read(relojProvider).ahora().toUtc();
    final String? fuente = horario.horario.fuente?.trim();
    final DateTime? actualizadoEl = horario.horario.actualizadoEl;
    if (horario.horario.estadoConfirmacion != EstadoConfirmacion.confirmado ||
        fuente == null ||
        fuente.isEmpty ||
        actualizadoEl == null ||
        actualizadoEl.toUtc().isAfter(
              ahoraUtc.add(toleranciaFechaFuturaHorario),
            ) ||
        horario.horario.turnos.isEmpty) {
      return null;
    }

    final EstadoRecordatorios? estadoActual = state.valueOrNull;
    final AnticipacionRecordatorio anticipacion = switch (estadoActual) {
      RecordatoriosSinConfigurar(
        :final AnticipacionRecordatorio anticipacionSugerida
      ) =>
        anticipacionSugerida,
      RecordatoriosActivos(:final AnticipacionRecordatorio anticipacion) =>
        anticipacion,
      RecordatoriosPausados(:final AnticipacionRecordatorio anticipacion) =>
        anticipacion,
      RecordatoriosPermisoNoConcedido(
        :final AnticipacionRecordatorio anticipacion
      ) =>
        anticipacion,
      RecordatoriosErrorDispositivo(
        :final AnticipacionRecordatorio anticipacion
      ) =>
        anticipacion,
      _ => AnticipacionRecordatorio.min30,
    };

    final ResultadoCalculoAvisos calculo =
        CalculadoraAvisosRecordatorio.calcular(
      barrioId: barrio.barrio.id,
      turnos: horario.horario.turnos,
      anticipacion: anticipacion,
      ahoraUtc: ahoraUtc,
    );
    if (calculo.turnosProgramables.isEmpty) {
      return null;
    }

    return _ContextoProgramable(
      barrio: barrio,
      horario: horario,
      calculo: calculo,
      advertencia: AdvertenciaDatosRecordatorio(
        desdeCache: barrio.origen == OrigenDato.cache ||
            horario.origen == OrigenDato.cache,
        horarioVencido: horario.fiabilidad == Fiabilidad.vencido,
        barrioVencido: barrio.fiabilidad == Fiabilidad.vencido,
        cantidadTurnosExcluidos: calculo.cantidadTurnosExcluidos,
        fuenteOficial: fuente,
        actualizadoEl: actualizadoEl,
      ),
    );
  }

  String _construirFirmaProgramacion({
    required String barrioId,
    required AnticipacionRecordatorio anticipacion,
    required List<TurnoProgramable> turnos,
    required bool datosConAdvertencia,
  }) {
    final String ids = turnos
        .map((TurnoProgramable item) => '${item.notificacionId}')
        .join(',');
    return '$barrioId|${anticipacion.minutos}|$datosConAdvertencia|$ids';
  }
}

class _ContextoProgramable {
  const _ContextoProgramable({
    required this.barrio,
    required this.horario,
    required this.calculo,
    required this.advertencia,
  });

  final BarrioConsultado barrio;
  final HorarioConsultado horario;
  final ResultadoCalculoAvisos calculo;
  final AdvertenciaDatosRecordatorio advertencia;
}

final AsyncNotifierProvider<RecordatoriosController, EstadoRecordatorios>
    recordatoriosControllerProvider =
    AsyncNotifierProvider<RecordatoriosController, EstadoRecordatorios>(
  RecordatoriosController.new,
);
