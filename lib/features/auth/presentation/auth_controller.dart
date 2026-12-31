import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/session/session.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/theme/font_scale.dart';
import '../domain/auth_repository.dart';
import 'auth_providers.dart';

class AuthController {
  AuthController(this._ref);
  final Ref _ref;

  /// Appelée au démarrage : reprend la session enregistrée, s'il y en a une.
  Future<void> restore() async {
    final saved = await _ref.read(tokenStorageProvider).read();
    if (saved != null) _apply(saved.user);
  }

  Future<void> login(String identifier, String password) async {
    final result = await _ref
        .read(authRepositoryProvider)
        .login(identifier.trim(), password);
    await _begin(result);
  }

  Future<void> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
    required UserRole role,
  }) async {
    final result = await _ref
        .read(authRepositoryProvider)
        .register(
          fullName: fullName,
          email: email,
          phone: phone,
          password: password,
          role: role,
        );
    await _begin(result);
  }

  Future<void> logout() async {
    final storage = _ref.read(tokenStorageProvider);
    final saved = await storage.read();
    if (saved != null) {
      try {
        await _ref.read(authRepositoryProvider).logout(saved.refreshToken);
      } catch (_) {
        // même si le serveur ne répond pas, on se déconnecte sur le téléphone
      }
    }
    await storage.clear();
    _ref.read(sessionProvider.notifier).clear();
  }

  Future<void> _begin(AuthResult result) async {
    await _ref
        .read(tokenStorageProvider)
        .save(
          user: result.user,
          accessToken: result.accessToken,
          refreshToken: result.refreshToken,
        );
    _apply(result.user);
  }

  void _apply(user) {
    _ref.read(fontScaleProvider.notifier).set(user.fontScale);
    _ref.read(sessionProvider.notifier).setSession(Session(user: user));
  }
}

final authControllerProvider = Provider<AuthController>(
  (ref) => AuthController(ref),
);
