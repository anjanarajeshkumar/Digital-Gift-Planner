// File generated manually based on google-services.json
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
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCmooyDak1znXVBQFk_6yRUhKWPEAt5jp4',
    appId: '1:438344419928:android:1ac611edefb68753d2d82d',
    messagingSenderId: '438344419928',
    projectId: 'digital-gift-planner',
    storageBucket: 'digital-gift-planner.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDUhq4liVQS4MFjcHnCsqKGe7E9QlmHeNE',
    appId: '1:438344419928:web:44f82c2857346f9ed2d82d',
    messagingSenderId: '438344419928',
    projectId: 'digital-gift-planner',
    authDomain: 'digital-gift-planner.firebaseapp.com',
    storageBucket: 'digital-gift-planner.firebasestorage.app',
    measurementId: 'G-XKRHK1SFR3',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCztXwaLqbCIlyib5Frv1IoKsfYqvBPU7o',
    appId: '1:438344419928:ios:954ab600c1247e3ed2d82d',
    messagingSenderId: '438344419928',
    projectId: 'digital-gift-planner',
    storageBucket: 'digital-gift-planner.firebasestorage.app',
    iosBundleId: 'com.example.digitalGiftPlanner',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCztXwaLqbCIlyib5Frv1IoKsfYqvBPU7o',
    appId: '1:438344419928:ios:954ab600c1247e3ed2d82d',
    messagingSenderId: '438344419928',
    projectId: 'digital-gift-planner',
    storageBucket: 'digital-gift-planner.firebasestorage.app',
    iosBundleId: 'com.example.digitalGiftPlanner',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDUhq4liVQS4MFjcHnCsqKGe7E9QlmHeNE',
    appId: '1:438344419928:web:dcde2dd430c5b120d2d82d',
    messagingSenderId: '438344419928',
    projectId: 'digital-gift-planner',
    authDomain: 'digital-gift-planner.firebaseapp.com',
    storageBucket: 'digital-gift-planner.firebasestorage.app',
    measurementId: 'G-VE1EJRVHXV',
  );

}