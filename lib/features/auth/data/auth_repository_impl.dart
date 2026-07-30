import 'dart:convert';

import '../../../core/errors/failures.dart';
import '../../../core/errors/result.dart';
import '../../../data/datasources/local/hive_boxes.dart';
import '../../../data/datasources/local/hive_service.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';

final class AuthRepositoryImpl implements AuthRepository {
  static final _sessionKey = 'loggedInUser';
  static final _accountsKey = 'accounts';

  final HiveService _service;

  AuthRepositoryImpl({HiveService? service})
      : _service = service ?? HiveService.instance;

  @override
  AuthUser? currentUser;

  Future<String?> _loadSession() async {
    final result = await _service.get<String>(HiveBoxes.auth, _sessionKey);
    return result.dataOrNull;
  }

  Future<void> _saveSession(String username) async {
    await _service.put(HiveBoxes.auth, _sessionKey, username);
  }

  Future<void> _clearSession() async {
    await _service.delete<String>(HiveBoxes.auth, _sessionKey);
  }

  Future<Map<String, String>> _getAccounts() async {
    final result = await _service.get<String>(HiveBoxes.auth, _accountsKey);
    if (result.dataOrNull case final data?) {
      return Map<String, String>.from(jsonDecode(data) as Map);
    }
    return {};
  }

  Future<void> _saveAccounts(Map<String, String> accounts) async {
    await _service.put(HiveBoxes.auth, _accountsKey, jsonEncode(accounts));
  }

  Future<AuthUser> _loadUser(String username) async {
    final result = await _service.get<String>(HiveBoxes.auth, 'user_$username');
    if (result.dataOrNull case final data?) {
      final map = Map<String, dynamic>.from(jsonDecode(data) as Map);
      return AuthUser(
        id: map['id'] as String,
        username: map['username'] as String,
        name: map['name'] as String?,
        email: map['email'] as String?,
        phone: map['phone'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
    }
    return AuthUser(
      id: username,
      username: username,
      name: username,
      createdAt: DateTime.now(),
    );
  }

  Future<void> _saveUser(AuthUser user) async {
    final data = jsonEncode({
      'id': user.id,
      'username': user.username,
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'createdAt': user.createdAt.toIso8601String(),
    });
    await _service.put(HiveBoxes.auth, 'user_${user.username}', data);
  }

  Future<AuthUser?> restoreSession() async {
    final username = await _loadSession();
    if (username == null) return null;
    final user = await _loadUser(username);
    currentUser = user;
    return user;
  }

  @override
  Future<Result<AuthUser>> login(String username, String password) async {
    try {
      final accounts = await _getAccounts();
      if (accounts[username] == null) {
        return const Error(AuthFailure(message: 'Account not found'));
      }
      if (accounts[username] != password) {
        return const Error(AuthFailure(message: 'Invalid password'));
      }
      final user = await _loadUser(username);
      currentUser = user;
      await _saveSession(username);
      return Success(user);
    } catch (e) {
      return Error(AuthFailure(message: 'Login failed: $e'));
    }
  }

  @override
  Future<Result<AuthUser>> createAccount({
    required String username,
    required String password,
    String? name,
    String? email,
    String? phone,
  }) async {
    try {
      final accounts = await _getAccounts();
      if (accounts.containsKey(username)) {
        return const Error(AuthFailure(message: 'Username already exists'));
      }
      if (username.length < 3) {
        return const Error(AuthFailure(message: 'Username must be at least 3 characters'));
      }
      if (password.length < 4) {
        return const Error(AuthFailure(message: 'Password must be at least 4 characters'));
      }

      accounts[username] = password;
      await _saveAccounts(accounts);

      final user = AuthUser(
        id: username,
        username: username,
        name: name ?? username,
        email: email,
        phone: phone,
        createdAt: DateTime.now(),
      );
      await _saveUser(user);
      currentUser = user;
      await _saveSession(username);
      return Success(user);
    } catch (e) {
      return Error(AuthFailure(message: 'Account creation failed: $e'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    currentUser = null;
    try {
      await _clearSession();
    } catch (_) {}
    return const Success(null);
  }

  @override
  Future<Result<AuthUser>> updateProfile({
    String? name,
    String? email,
    String? phone,
  }) async {
    final user = currentUser;
    if (user == null) {
      return const Error(AuthFailure(message: 'No authenticated user'));
    }
    final updated = user.copyWith(
      name: name ?? user.name,
      email: email ?? user.email,
      phone: phone ?? user.phone,
    );
    await _saveUser(updated);
    currentUser = updated;
    return Success(updated);
  }
}
