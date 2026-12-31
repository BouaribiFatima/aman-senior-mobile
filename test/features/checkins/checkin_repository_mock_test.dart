import 'package:aman_senior_mobile/features/checkins/data/checkin_repository_mock.dart';
import 'package:aman_senior_mobile/features/checkins/domain/checkin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fixedNow = DateTime(2027, 1, 12, 9, 0);
  late CheckinRepositoryMock repo;

  setUp(() {
    repo = CheckinRepositoryMock(
      now: () => fixedNow,
      currentSeniorId: () => 'u-khadija',
      delay: Duration.zero,
    );
  });

  test(
    'première confirmation, puis « déjà noté » avec la même heure',
    () async {
      final first = await repo.confirmToday();
      expect(first.alreadyConfirmed, isFalse);

      final second = await repo.confirmToday();
      expect(second.alreadyConfirmed, isTrue);
      expect(second.checkin.confirmedAt, first.checkin.confirmedAt);

      final today = await repo.getCheckins(
        'u-khadija',
        DateTime(2027, 1, 12),
        DateTime(2027, 1, 12),
      );
      expect(today.length, 1);
    },
  );

  test('historique de Khadija : 30 jours avec 4 jours manqués', () async {
    final list = await repo.getCheckins(
      'u-khadija',
      DateTime(2026, 12, 13),
      DateTime(2027, 1, 11),
    );
    expect(list.length, 26);
  });

  test('un autre senior n’a pas l’historique de Khadija', () async {
    final list = await repo.getCheckins(
      'u-new-1',
      DateTime(2026, 12, 13),
      DateTime(2027, 1, 11),
    );
    expect(list, isEmpty);
  });

  test('Checkin.fromJson lit l’exemple du contrat d’API', () {
    final c = Checkin.fromJson({
      'checkinDate': '2027-01-12',
      'confirmedAt': '2027-01-12T07:45:00Z',
    });
    expect(c.date, DateTime(2027, 1, 12));
    expect(c.confirmedAt.isUtc, isTrue);
    expect(c.confirmedAt.hour, 7);
  });
}
