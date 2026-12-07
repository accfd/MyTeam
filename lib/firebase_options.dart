// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Konfigurasi FirebaseOptions untuk Android (project: notifikasi-2411521007).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions belum dikonfigurasi untuk Web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions hanya dikonfigurasi untuk Android (Modul 3).',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBCS51jsppjxDXCb_2cjbYunqmvey_EDIA',
    appId: '1:857948397939:android:a57001e97779b363f16506',
    messagingSenderId: '857948397939',
    projectId: 'notifikasi-2411521007',
    storageBucket: 'notifikasi-2411521007.firebasestorage.app',
  );
}
