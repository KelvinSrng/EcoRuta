import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoruta_loja/app.dart';
import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'flujo E2E estado del recorrido contra emulador: estado oficial, cambio de barrio sin mezcla y simulación aislada',
      (WidgetTester tester) async {
    await initializeDateFormatting('es_EC');
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final String host =
        (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
            ? '10.0.2.2'
            : '127.0.0.1';
    firestore.useFirestoreEmulator(host, 8080);

    const String prefInicial =
        '{"barrioId":"san-sebastian","nombreRespaldo":"San Sebastián","seleccionadoEl":"2026-11-20T12:00:00.000Z"}';
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ecoruta.barrio_activo.v1': prefInicial,
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          firebaseFirestoreProvider.overrideWithValue(firestore),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 3));

    final Finder btnAbrirRecorrido =
        find.byKey(const Key('boton_abrir_estado_recorrido'));
    await tester.ensureVisible(btnAbrirRecorrido);
    await tester.tap(btnAbrirRecorrido);
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // En San Sebastián (semilla fresca < 2 h): estado oficial en recorrido
    expect(find.text(TextosEs.estadoEnRecorrido), findsOneWidget);

    // Probar modo Simulación (Demo) y verificar aislamiento de preferencia 001
    await tester.tap(find.byKey(const Key('boton_modo_simulacion_demo')));
    await tester.pumpAndSettle();
    expect(find.text(TextosEs.simulacionEtiquetaPersistente), findsOneWidget);
    await tester.tap(find.byKey(const Key('boton_simulacion_principal')));
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byKey(const Key('boton_simulacion_reiniciar')));
    await tester.pump();
    expect(prefs.getString('ecoruta.barrio_activo.v1'), prefInicial);

    // Regresar y cambiar a La Pradera (sin seguimiento publicado)
    await tester.pageBack();
    await tester.pumpAndSettle();

    final Finder btnCambiar = find.byKey(const Key('boton_cambiar_barrio'));
    await tester.ensureVisible(btnCambiar);
    await tester.tap(btnCambiar);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('item_barrio_la-pradera')));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    final Finder btnAbrirRecorrido2 =
        find.byKey(const Key('boton_abrir_estado_recorrido'));
    await tester.ensureVisible(btnAbrirRecorrido2);
    await tester.tap(btnAbrirRecorrido2);
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text(TextosEs.recorridoSinSeguimientoTitulo), findsOneWidget);
  });
}
