import 'package:aman_senior_mobile/core/errors/app_exception.dart';
import 'package:aman_senior_mobile/features/medications/data/intake_repository_mock.dart';
import 'package:aman_senior_mobile/features/medications/domain/intake.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _http(int code) => throwsA(
  isA<AppException>().having((e) => e.statusCode, 'statusCode', code),
);

void main() {
  late DateTime current;
  late IntakeRepositoryMock repo;
  final from = DateTime(2027, 1, 12).toUtc();
  final to = DateTime(2027, 1, 13).toUtc();

  setUp(() {
    current = DateTime(2027, 1, 12, 14, 0);
    repo = IntakeRepositoryMock(now: () => current, delay: Duration.zero);
  });

  Future<Intake> byId(String id) async => (await repo.getIntakes(
    'u-khadija',
    from,
    to,
  )).firstWhere((i) => i.id == id);

  test(
    'les quatre états sont présents, la prise ancienne est « manquée »',
    () async {
      final list = await repo.getIntakes('u-khadija', from, to);
      expect(list.length, 4);
      expect((await byId('in-1')).status, IntakeStatus.taken);
      expect((await byId('in-2')).status, IntakeStatus.missed);
      expect((await byId('in-3')).status, IntakeStatus.postponed);
      expect((await byId('in-4')).status, IntakeStatus.pending);
    },
  );

  test('une prise manquée ne peut plus être confirmée : 409', () async {
    await expectLater(repo.confirm('in-2'), _http(409));
  });

  test('confirmer une prise, puis la reconfirmer : 409', () async {
    final taken = await repo.confirm('in-4');
    expect(taken.status, IntakeStatus.taken);
    expect(taken.confirmedAt, isNotNull);
    await expectLater(repo.confirm('in-4'), _http(409));
  });

  test(
    'deux reports de 15 minutes au plus, le troisième est refusé : 409',
    () async {
      final before = await byId('in-3'); // déjà reportée 1 fois
      final second = await repo.postpone('in-3');
      expect(second.postponedCount, 2);
      expect(second.status, IntakeStatus.postponed);
      expect(
        second.scheduledAt,
        before.scheduledAt.add(const Duration(minutes: 15)),
      );
      await expectLater(repo.postpone('in-3'), _http(409));
    },
  );

  test(
    '60 minutes sans confirmation après le report : prise manquée',
    () async {
      await repo.postpone('in-3'); // nouvelle heure : 14:10
      current = DateTime(2027, 1, 12, 15, 11);
      expect((await byId('in-3')).status, IntakeStatus.missed);
    },
  );

  test('prise inconnue : 404, autre senior : liste vide', () async {
    await expectLater(repo.confirm('nope'), _http(404));
    expect(await repo.getIntakes('u-autre', from, to), isEmpty);
  });

  test('Intake.fromJson lit l’exemple du contrat d’API', () {
    final i = Intake.fromJson({
      'id': 'uuid',
      'medicationName': 'Metformine',
      'dosageNote': '1 comprimé avec le repas',
      'scheduledAt': '2027-01-12T08:00:00Z',
      'status': 'PENDING',
      'postponedCount': 0,
      'confirmedAt': null,
    });
    expect(i.status, IntakeStatus.pending);
    expect(i.scheduledAt.isUtc, isTrue);
    expect(i.confirmedAt, isNull);
  });
}
