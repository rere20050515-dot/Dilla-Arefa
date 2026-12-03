// File: lib/firebase_options.dart
// Konfigurasi Firebase Options untuk Android dan Web (Chrome)
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAHl3ZgYwicghrMQcpGFMKRdCzF9i3O5rU',
    appId: '1:376174296532:web:56d7b0b923a17068832a41',
    messagingSenderId: '376174296532',
    projectId: 'toko-inventaris-app-a4c33',
    authDomain: 'toko-inventaris-app-a4c33.firebaseapp.com',
    storageBucket: 'toko-inventaris-app-a4c33.firebasestorage.app',
    measurementId: 'G-EZ8MRYDLVD',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDhUa5KzQWrxL0EqLCXUfeS5y-FpjEkxUw',
    appId: '1:376174296532:android:6e4e1c8e45d2ca21832a41',
    messagingSenderId: '376174296532',
    projectId: 'toko-inventaris-app-a4c33',
    storageBucket: 'toko-inventaris-app-a4c33.firebasestorage.app',
  );
}
