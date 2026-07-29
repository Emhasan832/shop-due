import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/failures.dart';
import '../../../core/errors/firebase_error_handler.dart';
import '../../../core/errors/result.dart';

final class AuthRemoteSource {
  AuthRemoteSource({FirebaseAuth? firebaseAuth})
      : _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  Stream<User?> get idTokenChanges => _auth.idTokenChanges();
  Stream<User?> get userChanges => _auth.userChanges();

  User? get currentUser => _auth.currentUser;
  bool get isSignedIn => _auth.currentUser != null;

  Future<Result<UserCredential>> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return Success(credential);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }

  Future<Result<UserCredential>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return Success(credential);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }

  Future<Result<void>> signOut() async {
    try {
      await _auth.signOut();
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }

  Future<Result<void>> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }

  Future<Result<void>> updatePassword(String newPassword) async {
    try {
      await _auth.currentUser?.updatePassword(newPassword);
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }

  Future<Result<void>> verifyBeforeUpdateEmail(String newEmail) async {
    try {
      await _auth.currentUser?.verifyBeforeUpdateEmail(newEmail);
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }

  Future<Result<void>> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }

  Future<Result<void>> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }

  Future<Result<UserCredential>> signInWithCredential(
    AuthCredential credential,
  ) async {
    try {
      final result = await _auth.signInWithCredential(credential);
      return Success(result);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }

  Future<Result<String>> sendOtp(String phoneNumber) async {
    final completer = Completer<Result<String>>();
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (_) {},
      verificationFailed: (e) {
        if (!completer.isCompleted) {
          completer.complete(Error(FirebaseErrorHandler.handleAuthError(e)));
        }
      },
      codeSent: (verificationId, resendToken) {
        if (!completer.isCompleted) {
          completer.complete(Success(verificationId));
        }
      },
      codeAutoRetrievalTimeout: (_) {
        if (!completer.isCompleted) {
          completer.complete(
            Error(const AuthFailure(message: 'OTP request timed out')),
          );
        }
      },
    );
    return completer.future;
  }

  Future<Result<UserCredential>> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      return signInWithCredential(credential);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleAuthError(e));
    }
  }
}
