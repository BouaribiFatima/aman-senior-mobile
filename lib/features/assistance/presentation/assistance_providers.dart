import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/clock.dart';
import '../../../core/config/app_config.dart';
import '../data/assistance_repository_api.dart';
import '../data/assistance_repository_mock.dart';
import '../domain/assistance_repository.dart';

final assistanceRepositoryProvider = Provider<AssistanceRepository>((ref) {
  return AppConfig.useMock
      ? AssistanceRepositoryMock(now: ref.read(clockProvider))
      : AssistanceRepositoryApi();
});
