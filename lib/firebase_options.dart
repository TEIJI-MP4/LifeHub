import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration for LifeHub.
///
/// Only the web app is registered so far. Other platforms keep working
/// locally until their Firebase apps are registered.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'この端末向けのFirebaseアプリはまだ登録されていません。',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCk5DZGv7ZOfidWlSINCyA83v9SausHNmI',
    appId: '1:309879004631:web:8cbe5c88a32fa159467f92',
    messagingSenderId: '309879004631',
    projectId: 'lifehub-bdf51',
    authDomain: 'lifehub-bdf51.firebaseapp.com',
    storageBucket: 'lifehub-bdf51.firebasestorage.app',
  );
}
