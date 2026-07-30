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
    _restore();
    return const AuthNotifierInitial();
  }

  Future<void> _restore() async {
    final repo = ref.read(authRepositoryProvider) as dynamic;
    final user = await repo.restoreSession();
    if (user != null) {
      state = AuthNotifierAuthenticated(user);
    } else {
      state = const AuthNotifierUnauthenticated();
    }
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> login(String username, String password) async {
    state = const AuthNotifierLoading();
    final result = await _repository.login(username, password);
    result.fold(
      (user) {
        state = AuthNotifierAuthenticated(user);
      },
      (failure) {
        state = AuthNotifierError(failure.message);
      },
    );
  }

  Future<void> createAccount({
    required String username,
    required String password,
    String? name,
    String? email,
    String? phone,
  }) async {
    state = const AuthNotifierLoading();
    final result = await _repository.createAccount(
      username: username,
      password: password,
      name: name,
      email: email,
      phone: phone,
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
    String? email,
    String? phone,
  }) async {
    state = const AuthNotifierLoading();
    final result = await _repository.updateProfile(
      name: name,
      email: email,
      phone: phone,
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
