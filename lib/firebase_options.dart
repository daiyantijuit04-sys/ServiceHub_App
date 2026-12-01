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
    apiKey: 'AIzaSyB3oCPy4ZR5wuouuXRpKsTdagdNPCRVI_w',
    appId: '1:182431644166:web:1ab6cfecea2dc5d046a187',
    messagingSenderId: '182431644166',
    projectId: 'service-app-7eb0a',
    authDomain: 'service-app-7eb0a.firebaseapp.com',
    storageBucket: 'service-app-7eb0a.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB3oCPy4ZR5wuouuXRpKsTdagdNPCRVI_w',
    appId: '1:182431644166:web:1ab6cfecea2dc5d046a187',
    messagingSenderId: '182431644166',
    projectId: 'service-app-7eb0a',
    storageBucket: 'service-app-7eb0a.firebasestorage.app',
  );
}