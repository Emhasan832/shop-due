import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

import 'failures.dart';

abstract final class FirebaseErrorHandler {
  static Failure handleAuthError(Object error) {
    if (error is auth.FirebaseAuthException) {
      return switch (error.code) {
        'user-not-found' => const NotFoundFailure(
            message: 'No account found with this email',
          ),
        'wrong-password' => const AuthFailure(
            message: 'Incorrect password',
          ),
        'invalid-credential' => const AuthFailure(
            message: 'Invalid email or password',
          ),
        'invalid-email' => const ValidationFailure(
            message: 'Invalid email address',
          ),
        'user-disabled' => const AuthFailure(
            message: 'This account has been disabled',
          ),
        'email-already-in-use' => const AuthFailure(
            message: 'An account already exists with this email',
          ),
        'weak-password' => const ValidationFailure(
            message: 'Password is too weak',
          ),
        'operation-not-allowed' => const AuthFailure(
            message: 'This sign-in method is not allowed',
          ),
        'too-many-requests' => const AuthFailure(
            message: 'Too many attempts. Please try again later',
          ),
        'network-request-failed' => const NetworkFailure(
            message: 'Network error. Please check your connection',
          ),
        'requires-recent-login' => const AuthFailure(
            message: 'Please log in again to continue',
          ),
        'account-exists-with-different-credential' => const AuthFailure(
          message: 'An account already exists with a different sign-in method',
        ),
        'user-mismatch' => const AuthFailure(
            message: 'User mismatch. Please try again',
          ),
        'invalid-action-code' => const AuthFailure(
            message: 'Invalid or expired verification code',
          ),
        'expired-action-code' => const AuthFailure(
            message: 'Verification code has expired',
          ),
        _ => const AuthFailure(
            message: 'Authentication failed. Please try again',
          ),
      };
    }

    return UnknownFailure(message: error.toString());
  }

  static Failure handleFirestoreError(Object error) {
    if (error is firestore.FirebaseException) {
      return switch (error.code) {
        'not-found' => NotFoundFailure(
            message: error.message ?? 'Document not found',
          ),
        'already-exists' => const ServerFailure(
            message: 'This item already exists',
          ),
        'permission-denied' => const PermissionFailure(
            message: 'You do not have permission to perform this action',
          ),
        'unauthenticated' => const AuthFailure(
            message: 'Please sign in to continue',
          ),
        'cancelled' => const ServerFailure(
            message: 'Operation was cancelled',
          ),
        'invalid-argument' => ValidationFailure(
            message: error.message ?? 'Invalid data provided',
          ),
        'deadline-exceeded' => const TimeoutFailure(
            message: 'Request timed out. Please try again',
          ),
        'aborted' => const ServerFailure(
            message: 'Operation was aborted. Please retry',
          ),
        'out-of-range' => const NotFoundFailure(
            message: 'Requested data is out of range',
          ),
        'unimplemented' => const ServerFailure(
            message: 'This feature is not yet available',
          ),
        'internal' => const ServerFailure(
            message: 'Internal server error. Please try again',
          ),
        'unavailable' => const ServerFailure(
            message: 'Service temporarily unavailable',
          ),
        'data-loss' => const ServerFailure(
            message: 'Data integrity error',
          ),
        _ => ServerFailure(
            message: error.message ?? 'An unexpected error occurred',
          ),
      };
    }

    return UnknownFailure(message: error.toString());
  }

  static Failure handleGeneralError(Object error) {
    if (error is auth.FirebaseAuthException) return handleAuthError(error);
    if (error is firestore.FirebaseException) return handleFirestoreError(error);
    return UnknownFailure(message: error.toString());
  }
}
