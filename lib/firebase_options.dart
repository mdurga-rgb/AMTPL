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
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA6sUN4NdMKnGkMuMxlR6p9kwArVXL3yCU',
    appId: '1:983849208375:web:3fb339fd4dac599398cdb2',
    messagingSenderId: '983849208375',
    projectId: 'amtpl001',
    authDomain: 'amtpl001.firebaseapp.com',
    storageBucket: 'amtpl001.firebasestorage.app',
    measurementId: 'G-C975SWXTER',
  );
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBHF6sX-t1hL6lN494jEceI18F07jHh4TY',
    appId: '1:838861025348:android:0a78454c60d40373ac8c11',
    messagingSenderId: '838861025348',
    projectId: 'ggic001',
    storageBucket: 'ggic001.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB14EspiwwEjYX1IGtUQl5ADujlHb0X8hc',
    appId: '1:838861025348:ios:531a2878afa59d5eac8c11',
    messagingSenderId: '838861025348',
    projectId: 'ggic001',
    storageBucket: 'ggic001.firebasestorage.app',
    iosBundleId: 'com.amptl.myapp',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBSulTH3ECkIIxGS1uG8RTGjx1Xsm0_Bxw',
    appId: '1:983849208375:ios:84f24c56717b593e98cdb2',
    messagingSenderId: '983849208375',
    projectId: 'amtpl001',
    storageBucket: 'amtpl001.firebasestorage.app',
    iosBundleId: 'com.example.amtpl',
  );
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA6sUN4NdMKnGkMuMxlR6p9kwArVXL3yCU',
    appId: '1:983849208375:web:2e1569bb1fd3b9de98cdb2',
    messagingSenderId: '983849208375',
    projectId: 'amtpl001',
    authDomain: 'amtpl001.firebaseapp.com',
    storageBucket: 'amtpl001.firebasestorage.app',
    measurementId: 'G-C975SWXTER',
  );
}