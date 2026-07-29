import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/di/firebase_providers.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/auth_repository.dart';
import '../../domain/user.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteSource = ref.watch(authRemoteSourceProvider);
  final firestore = ref.watch(firestoreRemoteSourceProvider);
  return AuthRepositoryImpl(
    remoteSource: remoteSource,
    firestoreRemoteSource: firestore,
  );
});

final authStateChangesProvider = StreamProvider<AuthUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges;
});

final currentUserProvider = Provider<AuthUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.currentUser;
});

final isSignedInProvider = Provider<bool>((ref) {
  final user = ref.watch(authStateChangesProvider);
  return user.asData?.value != null;
});
