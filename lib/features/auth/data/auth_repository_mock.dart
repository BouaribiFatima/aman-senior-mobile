import '../../../core/errors/app_exception.dart';
import '../../../core/session/session.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

class _Account {
  _Account(this.user, this.password);
  final AppUser user;
  String password; // en clair : c'est un mock, aucune donnée réelle
}

class AuthRepositoryMock implements AuthRepository {
  AuthRepositoryMock({this.delay = const Duration(milliseconds: 450)}) {
    _accounts.addAll([
      _Account(
        const AppUser(
          id: 'u-khadija',
          fullName: 'Khadija Alaoui',
          email: 'khadija@example.ma',
          phone: '0612345678',
          role: UserRole.senior,
          checkinDeadline: '12:00',
        ),
        'Test1234!',
      ),
      _Account(
        const AppUser(
          id: 'u-youssef',
          fullName: 'Youssef Alaoui',
          email: 'youssef@example.ma',
          phone: '0698765432',
          role: UserRole.caregiver,
        ),
        'Test1234!',
      ),
    ]);
  }

  static const String demoResetCode = '123456';

  final Duration delay;
  final List<_Account> _accounts = [];
  final Map<String, String> _refreshTokens = {}; // refreshToken -> userId
  String? _pendingResetIdentifier;
  int _counter = 0;

  @override
  Future<AuthResult> login(String identifier, String password) async {
    await Future.delayed(delay);
    final account = _find(identifier.trim());
    if (account == null || account.password != password) {
      throw const AppException(
        'Identifiant ou mot de passe incorrect.',
        statusCode: 401,
      );
    }
    return _issue(account.user);
  }

  @override
  Future<AuthResult> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
    required UserRole role,
  }) async {
    await Future.delayed(delay);
    final emailT = email?.trim() ?? '';
    final phoneT = phone?.trim() ?? '';
    final errors = <String, String>{};
    if (fullName.trim().isEmpty) errors['fullName'] = 'Le nom est obligatoire.';
    if (emailT.isEmpty && phoneT.isEmpty) {
      errors['email'] = 'Indiquez un e-mail ou un téléphone.';
    }
    if (password.length < 8) errors['password'] = '8 caractères minimum';
    if (errors.isNotEmpty) {
      throw AppException(
        'Veuillez corriger les champs indiqués.',
        statusCode: 400,
        fieldErrors: errors,
      );
    }
    if ((emailT.isNotEmpty && _find(emailT) != null) ||
        (phoneT.isNotEmpty && _find(phoneT) != null)) {
      throw const AppException(
        'Cet identifiant est déjà utilisé.',
        statusCode: 409,
      );
    }
    final user = AppUser(
      id: 'u-new-${++_counter}',
      fullName: fullName.trim(),
      email: emailT.isEmpty ? null : emailT,
      phone: phoneT.isEmpty ? null : phoneT,
      role: role,
      checkinDeadline: role == UserRole.senior ? '12:00' : null,
    );
    _accounts.add(_Account(user, password));
    return _issue(user);
  }

  @override
  Future<TokenPair> refresh(String refreshToken) async {
    await Future.delayed(delay);
    // Rotation : l'ancien jeton est invalidé dès qu'il est utilisé.
    final userId = _refreshTokens.remove(refreshToken);
    if (userId == null) {
      throw const AppException(
        'Session expirée. Reconnectez-vous.',
        statusCode: 401,
      );
    }
    final issued = _issue(
      _accounts.firstWhere((a) => a.user.id == userId).user,
    );
    return TokenPair(
      accessToken: issued.accessToken,
      refreshToken: issued.refreshToken,
    );
  }

  @override
  Future<void> logout(String refreshToken) async {
    await Future.delayed(delay);
    _refreshTokens.remove(refreshToken);
  }

  @override
  Future<void> forgotPassword(String identifier) async {
    await Future.delayed(delay);
    // Le vrai serveur répond 204 même si l'identifiant n'existe pas.
    _pendingResetIdentifier = identifier.trim();
  }

  @override
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  }) async {
    await Future.delayed(delay);
    final identifier = _pendingResetIdentifier;
    final account = identifier == null ? null : _find(identifier);
    if (code != demoResetCode || account == null) {
      throw const AppException('Code invalide ou expiré.', statusCode: 410);
    }
    if (newPassword.length < 8) {
      throw const AppException(
        'Veuillez corriger les champs indiqués.',
        statusCode: 400,
        fieldErrors: {'newPassword': '8 caractères minimum'},
      );
    }
    account.password = newPassword;
    _pendingResetIdentifier = null;
  }

  _Account? _find(String identifier) {
    if (identifier.isEmpty) return null;
    final lower = identifier.toLowerCase();
    for (final a in _accounts) {
      if ((a.user.email ?? '').toLowerCase() == lower ||
          a.user.phone == identifier) {
        return a;
      }
    }
    return null;
  }

  AuthResult _issue(AppUser user) {
    _counter++;
    final access = 'mock-access-${user.id}-$_counter';
    final refresh = 'mock-refresh-${user.id}-$_counter';
    _refreshTokens[refresh] = user.id;
    return AuthResult(
      user: user,
      accessToken: access,
      refreshToken: refresh,
      expiresIn: 900,
    );
  }
}
