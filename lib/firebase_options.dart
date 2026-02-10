// File: firebase_options.dart
// Generated for FlutterFire, updated for Web + Android + iOS
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // 🔹 Web configuration
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyBRd6Y012jVf8rrat11N4S1IsCdaniC9ls",
    authDomain: "vlagit-d8c5f.firebaseapp.com",
    projectId: "vlagit-d8c5f",
    storageBucket: "vlagit-d8c5f.firebasestorage.app",
    messagingSenderId: "610941432795",
    appId: "1:610941432795:web:46f4a8ac31484e99fd6dfe",
    measurementId: "G-8BK2MYQ4J1",
  );

  // 🔹 Android configuration
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyCHIaAAPFNXPeI7U_H1ucAO3uQmCluekKc",
    appId: "1:610941432795:android:556ebecf67fecc93fd6dfe",
    messagingSenderId: "610941432795",
    projectId: "vlagit-d8c5f",
    storageBucket: "vlagit-d8c5f.firebasestorage.app",
  );

  // 🔹 iOS configuration
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyBKhiRyTB9VnsSwEpolWrMXicMlaU5dzBU",
    appId: "1:610941432795:ios:7ea13bac82bf124bfd6dfe",
    messagingSenderId: "610941432795",
    projectId: "vlagit-d8c5f",
    storageBucket: "vlagit-d8c5f.firebasestorage.app",
    iosBundleId: "com.example.linkap",
  );
}
