import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions is not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBooVAg_iQMPzy0meWVdG1eHUM8BDxxK0s',
    appId: '1:507138449296:android:26a2a4c65bb592edc51d15',
    messagingSenderId: '507138449296',
    projectId: 'reel-app-4e0b8',
    storageBucket: 'reel-app-4e0b8.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBooVAg_iQMPzy0meWVdG1eHUM8BDxxK0s',
    appId: '1:507138449296:android:26a2a4c65bb592edc51d15',
    messagingSenderId: '507138449296',
    projectId: 'reel-app-4e0b8',
    storageBucket: 'reel-app-4e0b8.firebasestorage.app',
    iosBundleId: 'com.example.reelAssignment',
  );
}
