// File konfigurasi Firebase untuk Android.
// Dibuat dari android/app/google-services.json (setara `flutterfire configure`).
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError('Sedia hanya dikonfigurasi untuk Android.');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBU-89AyLpO-cYimn4-6RTXHx4v_NMzfQU',
    appId: '1:29029729733:android:8251023506549d60faf7ac',
    messagingSenderId: '29029729733',
    projectId: 'sedia-kelompok11c',
    storageBucket: 'sedia-kelompok11c.firebasestorage.app',
  );
}
