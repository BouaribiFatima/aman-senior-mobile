import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/clock.dart';
import '../../../core/config/app_config.dart';
import '../../../core/session/session.dart';
import '../data/intake_repository_api.dart';
import '../data/intake_repository_mock.dart';
import '../domain/intake.dart';
import '../domain/intake_repository.dart';

final intakeRepositoryProvider = Provider<IntakeRepository>((ref) {
  return AppConfig.useMock
      ? IntakeRepositoryMock(now: ref.read(clockProvider))
      : IntakeRepositoryApi();
});

/// Les prises d'aujourd'hui (de minuit à minuit, heure locale).
class TodayIntakesNotifier extends AsyncNotifier<List<Intake>> {
  @override
  Future<List<Intake>> build() async {
    final seniorId = ref.watch(sessionProvider)?.user.id;
    if (seniorId == null) return [];
    final now = ref.read(clockProvider)();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);
    return ref
        .read(intakeRepositoryProvider)
        .getIntakes(seniorId, start.toUtc(), end.toUtc());
  }

  /// L'état ne change qu'après la réponse du serveur.
  Future<Intake> confirm(String intakeId) async {
    final updated = await ref.read(intakeRepositoryProvider).confirm(intakeId);
    _replace(updated);
    return updated;
  }

  Future<Intake> postpone(String intakeId) async {
    final updated = await ref.read(intakeRepositoryProvider).postpone(intakeId);
    _replace(updated);
    return updated;
  }

  void _replace(Intake updated) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      [for (final i in current) i.id == updated.id ? updated : i]
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt)),
    );
  }
}

final todayIntakesProvider =
    AsyncNotifierProvider<TodayIntakesNotifier, List<Intake>>(
      TodayIntakesNotifier.new,
    );
