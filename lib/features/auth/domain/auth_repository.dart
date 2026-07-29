import '../../../core/errors/result.dart';
import 'user.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> get authStateChanges;
  AuthUser? get currentUser;

  Future<Result<String>> sendOtp(String phoneNumber);

  Future<Result<AuthUser>> verifyOtp({
    required String verificationId,
    required String smsCode,
  });

  Future<Result<void>> signOut();

  Future<Result<AuthUser>> updateProfile({
    String? name,
    String? photoUrl,
  });
}
