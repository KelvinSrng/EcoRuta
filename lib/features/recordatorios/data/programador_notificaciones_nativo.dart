import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/textos/textos_es.dart';
import '../domain/anticipacion_recordatorio.dart';
import '../domain/programador_notificaciones_locales.dart';
import '../domain/turno_programable.dart';
import 'notificaciones_web_interop.dart';

class ProgramadorNotificacionesNativo
    implements ProgramadorNotificacionesLocales {
  ProgramadorNotificacionesNativo({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _zonaHorariaLoja = 'America/Guayaquil';
  static bool _zonasInicializadas = false;

  final FlutterLocalNotificationsPlugin _plugin;
  bool _inicializado = false;

  @override
  Future<void> inicializar() async {
    if (_inicializado) {
      return;
    }
    if (!_zonasInicializadas) {
      tz_data.initializeTimeZones();
      _zonasInicializadas = true;
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // FR-008: nunca solicitar permisos durante la inicialización en iOS.
    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    try {
      await _plugin.initialize(settings);
      _inicializado = true;
    } on MissingPluginException {
      // Entorno de pruebas VM sin canal nativo montado.
      _inicializado = true;
    } on PlatformException catch (error) {
      throw ExcepcionProgramacionLocal(
        error.message ?? 'No se pudo inicializar el programador local.',
      );
    }
  }

  @override
  Future<void> programarSemanal({
    required TurnoProgramable turno,
    required String nombreBarrio,
    required AnticipacionRecordatorio anticipacion,
    required bool datosConAdvertencia,
  }) async {
    await inicializar();

    final tz.Location ubicacionLoja = tz.getLocation(_zonaHorariaLoja);
    final DateTime disparo = turno.proximoDisparoLoja;
    final tz.TZDateTime fechaProgramada = tz.TZDateTime(
      ubicacionLoja,
      disparo.year,
      disparo.month,
      disparo.day,
      disparo.hour,
      disparo.minute,
    );

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      TextosEs.notificacionCanalId,
      TextosEs.notificacionCanalNombre,
      channelDescription: TextosEs.notificacionCanalDescripcion,
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final String titulo = TextosEs.notificacionTitulo(
      nombreBarrio: nombreBarrio,
      cruzaMedianoche: turno.cruzaMedianoche,
    );
    final String cuerpo = TextosEs.notificacionCuerpo(
      nombreFunda: turno.nombreFunda,
      horaInicio: turno.horaInicioEstimada.formatear(),
      horaFin: turno.horaFinEstimada.formatear(),
      datosConAdvertencia: datosConAdvertencia,
    );

    try {
      await _plugin.zonedSchedule(
        turno.notificacionId,
        titulo,
        cuerpo,
        fechaProgramada,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: nombreBarrio,
      );
    } on PlatformException catch (error) {
      throw ExcepcionProgramacionLocal(
        error.message ?? 'Error del dispositivo al programar recordatorio.',
      );
    } on Object catch (error) {
      throw ExcepcionProgramacionLocal(error.toString());
    }
  }

  @override
  Future<void> cancelarTodas() async {
    await inicializar();
    try {
      await _plugin.cancelAll();
    } on MissingPluginException {
      // Sin canal nativo en entorno de pruebas VM.
    } on PlatformException catch (error) {
      throw ExcepcionProgramacionLocal(
        error.message ?? 'Error del dispositivo al cancelar recordatorios.',
      );
    } on Object catch (error) {
      throw ExcepcionProgramacionLocal(error.toString());
    }
  }

  @override
  Future<int> contarPendientes() async {
    await inicializar();
    try {
      final List<PendingNotificationRequest> pendientes =
          await _plugin.pendingNotificationRequests();
      return pendientes.length;
    } on MissingPluginException {
      return 0;
    } on PlatformException catch (error) {
      throw ExcepcionProgramacionLocal(
        error.message ?? 'Error al consultar recordatorios pendientes.',
      );
    }
  }
}

class ProgramadorNotificacionesWeb implements ProgramadorNotificacionesLocales {
  ProgramadorNotificacionesWeb();

  final Map<int, Timer> _temporizadores = <int, Timer>{};

  @override
  Future<void> inicializar() async {}

  @override
  Future<void> programarSemanal({
    required TurnoProgramable turno,
    required String nombreBarrio,
    required AnticipacionRecordatorio anticipacion,
    required bool datosConAdvertencia,
  }) async {
    if (!soportaNotificacionesNavegador()) {
      throw const ExcepcionPlataformaNoSoportada(
        TextosEs.recordatoriosWebNoSoportadoDetalle,
      );
    }

    _temporizadores.remove(turno.notificacionId)?.cancel();

    final DateTime d = turno.proximoDisparoLoja;
    final DateTime disparoUtc = DateTime.utc(
      d.year,
      d.month,
      d.day,
      d.hour,
      d.minute,
    ).add(const Duration(hours: 5));
    final Duration espera = disparoUtc.difference(DateTime.now().toUtc());

    final String titulo = TextosEs.notificacionTitulo(
      nombreBarrio: nombreBarrio,
      cruzaMedianoche: turno.cruzaMedianoche,
    );
    final String cuerpo = TextosEs.notificacionCuerpo(
      nombreFunda: turno.nombreFunda,
      horaInicio: turno.horaInicioEstimada.formatear(),
      horaFin: turno.horaFinEstimada.formatear(),
      datosConAdvertencia: datosConAdvertencia,
    );

    if (espera > Duration.zero && espera <= const Duration(days: 7)) {
      _temporizadores[turno.notificacionId] = Timer(espera, () {
        _temporizadores.remove(turno.notificacionId);
        mostrarNotificacionNavegador(
          titulo: titulo,
          cuerpo: cuerpo,
          etiqueta: 'ecoruta-${turno.notificacionId}',
        );
      });
    }
  }

  @override
  Future<void> cancelarTodas() async {
    for (final Timer timer in _temporizadores.values) {
      timer.cancel();
    }
    _temporizadores.clear();
  }

  @override
  Future<int> contarPendientes() async => _temporizadores.length;
}

class ProgramadorNoOpEscritorio implements ProgramadorNotificacionesLocales {
  const ProgramadorNoOpEscritorio();

  @override
  Future<void> inicializar() async {}

  @override
  Future<void> programarSemanal({
    required TurnoProgramable turno,
    required String nombreBarrio,
    required AnticipacionRecordatorio anticipacion,
    required bool datosConAdvertencia,
  }) async {
    throw const ExcepcionPlataformaNoSoportada(
      'Las notificaciones locales reales solo están disponibles en Android e iOS.',
    );
  }

  @override
  Future<void> cancelarTodas() async {}

  @override
  Future<int> contarPendientes() async => 0;
}

ProgramadorNotificacionesLocales crearProgramadorNotificacionesPorDefecto() {
  if (kIsWeb) {
    return ProgramadorNotificacionesWeb();
  }
  if (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    return ProgramadorNotificacionesNativo();
  }
  return const ProgramadorNoOpEscritorio();
}
