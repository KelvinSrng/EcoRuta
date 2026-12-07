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
      'flujo completo contra emulador: primer uso, búsqueda, selección, reinicio y cambio',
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

    SharedPreferences.setMockInitialValues(<String, Object>{});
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

    expect(find.text(TextosEs.seleccionTitulo), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('campo_busqueda_barrio')),
      'san sebastian',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('item_barrio_san-sebastian')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('titulo_barrio_activo')), findsOneWidget);
    expect(find.text('San Sebastián'), findsOneWidget);

    // Simula reapertura de la app leyendo la misma preferencia persistida.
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

    expect(find.byKey(const Key('titulo_barrio_activo')), findsOneWidget);
    expect(find.text('San Sebastián'), findsOneWidget);

    await tester.tap(find.byKey(const Key('boton_cambiar_barrio')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('item_barrio_jipiro')));
    await tester.pumpAndSettle();

    expect(find.text('Jipiro'), findsOneWidget);
  });
}
