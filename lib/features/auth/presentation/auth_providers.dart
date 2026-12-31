import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../data/auth_repository_api.dart';
import '../data/auth_repository_mock.dart';
import '../domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AppConfig.useMock ? AuthRepositoryMock() : AuthRepositoryApi();
});
