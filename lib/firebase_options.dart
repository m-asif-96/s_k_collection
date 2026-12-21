// Generated from Firebase project `sk-collection-pk` (`SK Collection Web`).
// To regenerate for additional platforms (Android/iOS), run:
//   flutterfire configure --project=sk-collection-pk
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
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions are currently configured for Web only. '
          'Run `flutterfire configure --project=sk-collection-pk` to add ${defaultTargetPlatform.name}.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDifPVdzqBR8WQz3HGxpEC4kN8puwhtHjk',
    appId: '1:859541287209:web:039525525e506158934738',
    messagingSenderId: '859541287209',
    projectId: 'sk-collection-pk',
    authDomain: 'sk-collection-pk.firebaseapp.com',
    storageBucket: 'sk-collection-pk.firebasestorage.app',
  );
}
