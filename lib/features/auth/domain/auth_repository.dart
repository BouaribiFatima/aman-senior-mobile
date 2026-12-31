import '../../../core/session/session.dart';
import 'app_user.dart';

class AuthResult {
  const AuthResult({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });
  final AppUser user;
  final String accessToken;
  final String refreshToken;
  final int expiresIn; // secondes (900 = 15 minutes)
}

class TokenPair {
  const TokenPair({required this.accessToken, required this.refreshToken});
  final String accessToken;
  final String refreshToken;
}

abstract class AuthRepository {
  Future<AuthResult> login(String identifier, String password);

  Future<AuthResult> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
    required UserRole role,
  });

  Future<TokenPair> refresh(String refreshToken);
  Future<void> logout(String refreshToken);
  Future<void> forgotPassword(String identifier);
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  });
}
