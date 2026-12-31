import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/clock.dart';
import '../../../core/config/app_config.dart';
import '../../../core/session/session.dart';
import '../data/checkin_repository_api.dart';
import '../data/checkin_repository_mock.dart';
import '../domain/checkin.dart';
import '../domain/checkin_repository.dart';

final checkinRepositoryProvider = Provider<CheckinRepository>((ref) {
  if (AppConfig.useMock) {
    return CheckinRepositoryMock(
      now: ref.read(clockProvider),
      currentSeniorId: () => ref.read(sessionProvider)?.user.id,
    );
  }
  return CheckinRepositoryApi();
});

/// La confirmation d'aujourd'hui : null tant que le senior n'a pas confirmé.
class CheckinTodayNotifier extends AsyncNotifier<Checkin?> {
  @override
  Future<Checkin?> build() async {
    final seniorId = ref.watch(sessionProvider)?.user.id;
    if (seniorId == null) return null;
    final today = dateOnly(ref.read(clockProvider)());
    final list = await ref
        .read(checkinRepositoryProvider)
        .getCheckins(seniorId, today, today);
    return list.isEmpty ? null : list.first;
  }

  /// L'état ne change qu'APRÈS la réponse : « Confirmé » n'apparaît jamais avant.
  Future<CheckinResult> confirm() async {
    final result = await ref.read(checkinRepositoryProvider).confirmToday();
    state = AsyncData(result.checkin);
    return result;
  }
}

final checkinTodayProvider =
    AsyncNotifierProvider<CheckinTodayNotifier, Checkin?>(
      CheckinTodayNotifier.new,
    );
