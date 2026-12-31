import '../../../core/clock.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/checkin.dart';
import '../domain/checkin_repository.dart';

class CheckinRepositoryMock implements CheckinRepository {
  CheckinRepositoryMock({
    required this.now,
    required this.currentSeniorId,
    this.delay = const Duration(milliseconds: 450),
  }) {
    _seedKhadija();
  }

  final Now now;
  final String? Function() currentSeniorId;
  final Duration delay;
  final Map<String, Map<String, Checkin>> _byUser = {};

  /// 30 jours d'historique pour Khadija, avec 4 jours manqués (guide, section 8).
  void _seedKhadija() {
    final today = dateOnly(now());
    const missed = {3, 9, 17, 24};
    final days = <String, Checkin>{};
    for (var i = 1; i <= 30; i++) {
      if (missed.contains(i)) continue;
      final day = DateTime(today.year, today.month, today.day - i);
      days[dateKey(day)] = Checkin(
        date: day,
        confirmedAt: DateTime(day.year, day.month, day.day, 7, 45).toUtc(),
      );
    }
    _byUser['u-khadija'] = days;
  }

  @override
  Future<CheckinResult> confirmToday() async {
    await Future.delayed(delay);
    final id = currentSeniorId();
    if (id == null) {
      throw const AppException(
        'Session expirée. Reconnectez-vous.',
        statusCode: 401,
      );
    }
    final today = dateOnly(now());
    final days = _byUser.putIfAbsent(id, () => {});
    final existing = days[dateKey(today)];
    if (existing != null) {
      return CheckinResult(checkin: existing, alreadyConfirmed: true);
    }
    final created = Checkin(date: today, confirmedAt: now().toUtc());
    days[dateKey(today)] = created;
    return CheckinResult(checkin: created, alreadyConfirmed: false);
  }

  @override
  Future<List<Checkin>> getCheckins(
    String seniorId,
    DateTime from,
    DateTime to,
  ) async {
    await Future.delayed(delay);
    final start = dateOnly(from);
    final end = dateOnly(to);
    final list =
        (_byUser[seniorId] ?? {}).values
            .where((c) => !c.date.isBefore(start) && !c.date.isAfter(end))
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return list;
  }
}
