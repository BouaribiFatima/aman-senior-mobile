import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../features/auth/domain/app_user.dart';

class SavedSession {
  const SavedSession({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });
  final AppUser user;
  final String accessToken;
  final String refreshToken;
}

class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';
  static const _kUser = 'user_json';

  Future<void> save({
    required AppUser user,
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _kAccess, value: accessToken);
    await _storage.write(key: _kRefresh, value: refreshToken);
    await _storage.write(key: _kUser, value: jsonEncode(user.toJson()));
  }

  Future<SavedSession?> read() async {
    final access = await _storage.read(key: _kAccess);
    final refresh = await _storage.read(key: _kRefresh);
    final userJson = await _storage.read(key: _kUser);
    if (access == null || refresh == null || userJson == null) return null;
    try {
      return SavedSession(
        user: AppUser.fromJson(jsonDecode(userJson) as Map<String, dynamic>),
        accessToken: access,
        refreshToken: refresh,
      );
    } catch (_) {
      await clear(); // données illisibles : on repart de zéro
      return null;
    }
  }

  Future<void> clear() => _storage.deleteAll();
}

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());
