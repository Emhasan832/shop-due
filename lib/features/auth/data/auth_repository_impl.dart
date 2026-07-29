import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../../core/core.dart';
import '../../../data/datasources/remote/auth_remote_source.dart';
import '../../../data/datasources/remote/firestore_remote_source.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';

final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteSource remoteSource,
    required FirestoreRemoteSource firestoreRemoteSource,
  })  : _remoteSource = remoteSource,
        _firestore = firestoreRemoteSource;

  static const _usersCollection = 'users';

  final AuthRemoteSource _remoteSource;
  final FirestoreRemoteSource _firestore;

  @override
  Stream<AuthUser?> get authStateChanges =>
      _remoteSource.authStateChanges.map(_mapFirebaseUser);

  @override
  AuthUser? get currentUser => _mapFirebaseUser(_remoteSource.currentUser);

  AuthUser? _mapFirebaseUser(fb.User? firebaseUser) {
    if (firebaseUser == null) return null;
    return AuthUser(
      id: firebaseUser.uid,
      phone: firebaseUser.phoneNumber ?? '',
      name: firebaseUser.displayName,
      email: firebaseUser.email,
      photoUrl: firebaseUser.photoURL,
      createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
      updatedAt: firebaseUser.metadata.lastSignInTime ?? DateTime.now(),
    );
  }

  @override
  Future<Result<String>> sendOtp(String phoneNumber) async {
    return _remoteSource.sendOtp(phoneNumber);
  }

  @override
  Future<Result<AuthUser>> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    final result = await _remoteSource.verifyOtp(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return result.fold(
      (credential) async {
        final firebaseUser = credential.user;
        if (firebaseUser == null) {
          return Error(const AuthFailure(message: 'Sign in failed'));
        }
        final user = _mapFirebaseUser(firebaseUser);
        if (user == null) {
          return Error(const AuthFailure(message: 'Failed to parse user'));
        }
        await _saveUserProfile(user);
        return Success(user);
      },
      (failure) => Error(failure),
    );
  }

  Future<void> _saveUserProfile(AuthUser user) async {
    try {
      await _firestore.set(
        collection: _usersCollection,
        id: user.id,
        data: {
          'id': user.id,
          'phone': user.phone,
          'name': user.name ?? '',
          'email': user.email ?? '',
          'photoUrl': user.photoUrl ?? '',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );
    } catch (e, st) {
      AppLogger.error('Failed to save user profile', e, st);
    }
  }

  @override
  Future<Result<void>> signOut() async {
    return _remoteSource.signOut();
  }

  @override
  Future<Result<AuthUser>> updateProfile({
    String? name,
    String? photoUrl,
  }) async {
    final firebaseUser = _remoteSource.currentUser;
    if (firebaseUser == null) {
      return Error(const AuthFailure(message: 'No authenticated user'));
    }
    try {
      if (name != null) {
        await firebaseUser.updateDisplayName(name);
      }
      if (photoUrl != null) {
        await firebaseUser.updatePhotoURL(photoUrl);
      }
      await firebaseUser.reload();
      final updated = _remoteSource.currentUser;
      final user = _mapFirebaseUser(updated);
      if (user == null) {
        return Error(const AuthFailure(message: 'Failed to load profile'));
      }
      try {
        final updateData = <String, dynamic>{
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (name != null) updateData['name'] = name;
        if (photoUrl != null) updateData['photoUrl'] = photoUrl;
        await _firestore.update(
          collection: _usersCollection,
          id: user.id,
          data: updateData,
        );
      } catch (e, st) {
        AppLogger.error('Failed to update Firestore profile', e, st);
      }
      return Success(user);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }
}
