import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/result.dart';
import '../../domain/auth_repository.dart';
import '../../domain/user.dart';
import 'auth_providers.dart';

sealed class AuthNotifierState {
  const AuthNotifierState();
}

final class AuthNotifierInitial extends AuthNotifierState {
  const AuthNotifierInitial();
}

final class AuthNotifierLoading extends AuthNotifierState {
  const AuthNotifierLoading();
}

final class AuthNotifierAuthenticated extends AuthNotifierState {
  final AuthUser user;
  const AuthNotifierAuthenticated(this.user);
}

final class AuthNotifierUnauthenticated extends AuthNotifierState {
  const AuthNotifierUnauthenticated();
}

final class AuthNotifierError extends AuthNotifierState {
  final String message;
  const AuthNotifierError(this.message);
}

final class AuthNotifierOtpSent extends AuthNotifierState {
  final String verificationId;
  const AuthNotifierOtpSent(this.verificationId);
}

final class AuthNotifierProfileUpdated extends AuthNotifierState {
  final AuthUser user;
  const AuthNotifierProfileUpdated(this.user);
}

final class AuthNotifierSigningOut extends AuthNotifierState {
  const AuthNotifierSigningOut();
}

final authNotifierProvider =
    NotifierProvider<AuthNotifier, AuthNotifierState>(AuthNotifier.new);

final class AuthNotifier extends Notifier<AuthNotifierState> {
  @override
  AuthNotifierState build() {
    ref.listen(authStateChangesProvider, (previous, next) {
      next.whenData((user) {
        if (user != null) {
          if (state is! AuthNotifierAuthenticated) {
            state = AuthNotifierAuthenticated(user);
          }
        } else {
          if (state is! AuthNotifierUnauthenticated &&
              state is! AuthNotifierInitial) {
            state = const AuthNotifierUnauthenticated();
          }
        }
      });
    });
    return const AuthNotifierInitial();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> sendOtp(String phoneNumber) async {
    state = const AuthNotifierLoading();
    final result = await _repository.sendOtp(phoneNumber);
    result.fold(
      (verificationId) {
        state = AuthNotifierOtpSent(verificationId);
      },
      (failure) {
        state = AuthNotifierError(failure.message);
      },
    );
  }

  Future<void> verifyOtp(String smsCode) async {
    final current = state;
    if (current is! AuthNotifierOtpSent) return;
    state = const AuthNotifierLoading();
    final result = await _repository.verifyOtp(
      verificationId: current.verificationId,
      smsCode: smsCode,
    );
    result.fold(
      (user) {
        state = AuthNotifierAuthenticated(user);
      },
      (failure) {
        state = AuthNotifierError(failure.message);
      },
    );
  }

  Future<void> signOut() async {
    state = const AuthNotifierSigningOut();
    final result = await _repository.signOut();
    result.fold(
      (_) {
        state = const AuthNotifierUnauthenticated();
      },
      (failure) {
        state = AuthNotifierError(failure.message);
      },
    );
  }

  Future<void> updateProfile({
    String? name,
    String? photoUrl,
  }) async {
    state = const AuthNotifierLoading();
    final result = await _repository.updateProfile(
      name: name,
      photoUrl: photoUrl,
    );
    result.fold(
      (user) {
        state = AuthNotifierProfileUpdated(user);
      },
      (failure) {
        state = AuthNotifierError(failure.message);
      },
    );
  }

  void reset() => state = const AuthNotifierInitial();
}
