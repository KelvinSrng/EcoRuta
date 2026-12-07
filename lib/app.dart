import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/tema/tema_app.dart';
import 'core/textos/textos_es.dart';
import 'core/widgets/shell_principal.dart';
import 'features/barrios/application/barrio_activo_controller.dart';
import 'features/barrios/domain/estado_barrio_activo.dart';
import 'features/barrios/presentation/barrio_activo_screen.dart';
import 'features/barrios/presentation/seleccion_barrio_screen.dart';
import 'features/guia_residuos/domain/filtro_guia_inicial.dart';
import 'features/guia_residuos/presentation/guia_residuos_screen.dart';
import 'features/recorrido/presentation/estado_recorrido_screen.dart';
import 'features/recordatorios/presentation/recordatorios_screen.dart';

class EcoRutaApp extends StatelessWidget {
  const EcoRutaApp({super.key});

  static const String rutaInicio = '/';
  static const String rutaSeleccionBarrio = '/seleccion-barrio';
  static const String rutaGuiaResiduos = '/guia-residuos';
  static const String rutaRecordatorios = '/recordatorios';
  static const String rutaEstadoRecorrido = '/estado-recorrido';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: TextosEs.appTitle,
      debugShowCheckedModeBanner: false,
      theme: TemaApp.construir(),
      locale: const Locale('es', 'EC'),
      supportedLocales: const <Locale>[
        Locale('es', 'EC'),
        Locale('es'),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      initialRoute: rutaInicio,
      onGenerateRoute: (RouteSettings settings) {
        switch (settings.name) {
          case rutaSeleccionBarrio:
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const SeleccionBarrioScreen(),
            );
          case rutaGuiaResiduos:
            final FiltroGuiaInicial? filtro =
                settings.arguments is FiltroGuiaInicial
                    ? settings.arguments as FiltroGuiaInicial
                    : null;
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => GuiaResiduosScreen(filtroInicial: filtro),
            );
          case rutaRecordatorios:
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const RecordatoriosScreen(),
            );
          case rutaEstadoRecorrido:
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const EstadoRecorridoScreen(),
            );
          case rutaInicio:
          default:
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const _InicioEcoRuta(),
            );
        }
      },
    );
  }
}

class _InicioEcoRuta extends ConsumerStatefulWidget {
  const _InicioEcoRuta();

  @override
  ConsumerState<_InicioEcoRuta> createState() => _InicioEcoRutaState();
}

class _InicioEcoRutaState extends ConsumerState<_InicioEcoRuta> {
  int _indiceTab = 0;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<EstadoBarrioActivo> estadoAsync =
        ref.watch(barrioActivoControllerProvider);

    final Widget cuerpo = switch (_indiceTab) {
      1 => const GuiaResiduosScreen(),
      2 => const RecordatoriosScreen(),
      3 => const EstadoRecorridoScreen(),
      _ => estadoAsync.valueOrNull is BarrioSinSeleccion
          ? const SeleccionBarrioScreen()
          : const BarrioActivoScreen(),
    };

    return ShellPrincipal(
      indiceActual: _indiceTab,
      onCambiarIndice: (int nuevoIndice) {
        if (_indiceTab == nuevoIndice) {
          return;
        }
        setState(() {
          _indiceTab = nuevoIndice;
        });
      },
      cuerpo: cuerpo,
    );
  }
}
