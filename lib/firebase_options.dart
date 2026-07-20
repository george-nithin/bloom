// File generated from GoogleService-Info.plist + google-services.json
// Project: bloom-771b5
// DO NOT EDIT — regenerate with: flutterfire configure

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return ios;
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA8wY3YK7zBsE0e8KG3joFbRnIN5kuOT1g',
    appId: '1:237526443347:ios:5d67b6d9e1f8731ae7ada6',
    messagingSenderId: '237526443347',
    projectId: 'bloom-771b5',
    storageBucket: 'bloom-771b5.firebasestorage.app',
    iosBundleId: 'com.bloom.app.bloom',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBO2zZcQ8OPPl9kFCLtGz2n7PIdCRKXfsA',
    appId: '1:237526443347:android:e2ccb22a14fad6b9e7ada6',
    messagingSenderId: '237526443347',
    projectId: 'bloom-771b5',
    storageBucket: 'bloom-771b5.firebasestorage.app',
  );
}
