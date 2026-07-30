import '../../../core/errors/result.dart';
import 'user.dart';

abstract interface class AuthRepository {
  AuthUser? get currentUser;

  Future<Result<AuthUser>> login(String username, String password);

  Future<Result<AuthUser>> createAccount({
    required String username,
    required String password,
    String? name,
    String? email,
    String? phone,
  });

  Future<Result<void>> signOut();

  Future<Result<AuthUser>> updateProfile({
    String? name,
    String? email,
    String? phone,
  });
}
