import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Platform not supported');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA2p4hkA1-1HvMlSivousMNDEX5JNOCVoA',
    appId: '1:1001451809106:android:000be322722048bb27728b',
    messagingSenderId: '1001451809106',
    projectId: 'najm-router',
    storageBucket: 'najm-router.appspot.com',
  );
}
