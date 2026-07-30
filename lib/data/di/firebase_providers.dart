import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/remote/auth_remote_source.dart';
import '../datasources/remote/firestore_remote_source.dart';

final firebaseAvailableProvider = Provider<bool>((ref) {
  try {
    Firebase.app();
    return true;
  } catch (_) {
    return false;
  }
});

final firebaseAppProvider = Provider<FirebaseApp>((ref) {
  throw UnimplementedError(
    'Firebase must be initialized before accessing this provider. '
    'Ensure WidgetsFlutterBinding.ensureInitialized() and '
    'Firebase.initializeApp() are called in main().',
  );
});

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final authRemoteSourceProvider = Provider<AuthRemoteSource>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return AuthRemoteSource(firebaseAuth: auth);
});

final firestoreRemoteSourceProvider = Provider<FirestoreRemoteSource>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return FirestoreRemoteSource(firestore: firestore);
});

final authStateProvider = StreamProvider<User?>((ref) {
  final authSource = ref.watch(authRemoteSourceProvider);
  return authSource.authStateChanges;
});

final currentUserProvider = Provider<User?>((ref) {
  final authSource = ref.watch(authRemoteSourceProvider);
  return authSource.currentUser;
});

final isSignedInProvider = Provider<bool>((ref) {
  final authSource = ref.watch(authRemoteSourceProvider);
  return authSource.isSignedIn;
});
