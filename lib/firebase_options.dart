import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions belum dikonfigurasi untuk platform Web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions tidak didukung untuk platform ini.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCfq7vYKjPd9Unb6pB812mpi4hZ5kO4u3M',
    appId: '1:284494441004:android:81ea7f995416b27697ff89',
    messagingSenderId: '284494441004',
    projectId: 'kuisku-uny-app',
    storageBucket: 'kuisku-uny-app.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBX16k_6MXKxfpHsqB8oCOa81c3f55h13M',
    appId: '1:284494441004:ios:46c4e9d4dac2629e97ff89',
    messagingSenderId: '284494441004',
    projectId: 'kuisku-uny-app',
    storageBucket: 'kuisku-uny-app.firebasestorage.app',
    iosBundleId: 'com.uny.kuisku.kuisku',
  );
}
