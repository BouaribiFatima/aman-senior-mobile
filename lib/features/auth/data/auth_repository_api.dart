import '../../../core/session/session.dart';
import '../domain/auth_repository.dart';

class AuthRepositoryApi implements AuthRepository {
  static const _todo = 'Disponible à l’étape 10 (couche réseau).';

  @override
  Future<AuthResult> login(String identifier, String password) =>
      throw UnimplementedError(_todo);

  @override
  Future<AuthResult> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
    required UserRole role,
  }) => throw UnimplementedError(_todo);

  @override
  Future<TokenPair> refresh(String refreshToken) =>
      throw UnimplementedError(_todo);

  @override
  Future<void> logout(String refreshToken) => throw UnimplementedError(_todo);

  @override
  Future<void> forgotPassword(String identifier) =>
      throw UnimplementedError(_todo);

  @override
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  }) => throw UnimplementedError(_todo);
}
