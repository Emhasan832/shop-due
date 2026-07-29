import 'package:firebase_core/firebase_core.dart';

abstract final class FirebaseConfig {
  static FirebaseOptions get defaultOptions => _defaultOptions;

  static FirebaseOptions get stagingOptions => _stagingOptions;

  static FirebaseOptions get productionOptions => _productionOptions;

  static FirebaseOptions optionsFor(Flavor flavor) => switch (flavor) {
        Flavor.dev => _defaultOptions,
        Flavor.staging => _stagingOptions,
        Flavor.prod => _productionOptions,
      };
}

enum Flavor { dev, staging, prod }

const FirebaseOptions _defaultOptions = FirebaseOptions(
  apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
  appId: String.fromEnvironment('FIREBASE_APP_ID'),
  messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
  projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
  authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
  storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
);

const FirebaseOptions _stagingOptions = FirebaseOptions(
  apiKey: String.fromEnvironment('FIREBASE_API_KEY_STAGING'),
  appId: String.fromEnvironment('FIREBASE_APP_ID_STAGING'),
  messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID_STAGING'),
  projectId: String.fromEnvironment('FIREBASE_PROJECT_ID_STAGING'),
  authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN_STAGING'),
  storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET_STAGING'),
);

const FirebaseOptions _productionOptions = FirebaseOptions(
  apiKey: String.fromEnvironment('FIREBASE_API_KEY_PROD'),
  appId: String.fromEnvironment('FIREBASE_APP_ID_PROD'),
  messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID_PROD'),
  projectId: String.fromEnvironment('FIREBASE_PROJECT_ID_PROD'),
  authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN_PROD'),
  storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET_PROD'),
);
