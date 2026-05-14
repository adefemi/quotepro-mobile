import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'replace-me',
    appId: '1:000000000000:web:replaceme',
    messagingSenderId: '000000000000',
    projectId: 'quotepro-placeholder',
    authDomain: 'quotepro-placeholder.firebaseapp.com',
    storageBucket: 'quotepro-placeholder.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'replace-me',
    appId: '1:000000000000:android:replaceme',
    messagingSenderId: '000000000000',
    projectId: 'quotepro-placeholder',
    storageBucket: 'quotepro-placeholder.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'replace-me',
    appId: '1:000000000000:ios:replaceme',
    messagingSenderId: '000000000000',
    projectId: 'quotepro-placeholder',
    storageBucket: 'quotepro-placeholder.appspot.com',
    iosBundleId: 'com.quotepro.providerMobile',
  );
}
