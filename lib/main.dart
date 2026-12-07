import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/barrios/application/providers.dart';
import 'firebase_options.dart';

const bool _usarEmulador = bool.fromEnvironment('USAR_EMULADOR');
const String _emuladorHost = String.fromEnvironment('EMULADOR_HOST');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_EC');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  try {
    firestore.settings = const Settings(persistenceEnabled: true);
  } on Object catch (_) {
    // En navegadores sin IndexedDB o con múltiples pestañas, continúa sin persistencia local.
  }
  if (_usarEmulador) {
    final String hostPorDefecto =
        (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
            ? '10.0.2.2'
            : '127.0.0.1';
    final String host =
        _emuladorHost.trim().isNotEmpty ? _emuladorHost.trim() : hostPorDefecto;
    firestore.useFirestoreEmulator(host, 8080);
    if (kDebugMode) {
      developer.log(
        'Firestore emulador configurado en ${firestore.settings.host} '
        '(ssl=${firestore.settings.sslEnabled})',
        name: 'ecoruta.firebase',
      );
    }
  }

  final SharedPreferences prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: <Override>[
        firebaseFirestoreProvider.overrideWithValue(firestore),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const EcoRutaApp(),
    ),
  );
}
