// Configuración pública de cliente Firebase para EcoRuta Loja.
// Web apunta al proyecto `ecoruta-loja`; Android/iOS conservan configuración de emulador
// hasta registrar apps móviles con `flutterfire configure`
// (no incluir claves de servicio ni secretos administrativos en el repositorio).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDKBeoy3iqf7XEE6lrYMJpBI6GnGilsbFY',
    appId: '1:184729966399:web:de69fbb548537be712658a',
    messagingSenderId: '184729966399',
    projectId: 'ecoruta-loja',
    authDomain: 'ecoruta-loja.firebaseapp.com',
    storageBucket: 'ecoruta-loja.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'emulator-only-api-key',
    appId: '1:000000000000:android:ecorutaloja',
    messagingSenderId: '000000000000',
    projectId: 'ecoruta-loja-dev',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'emulator-only-api-key',
    appId: '1:000000000000:ios:ecorutaloja',
    messagingSenderId: '000000000000',
    projectId: 'ecoruta-loja-dev',
    iosBundleId: 'ec.gob.loja.ecoruta',
  );
}
