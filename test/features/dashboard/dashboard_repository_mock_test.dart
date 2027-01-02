import 'package:aman_senior_mobile/core/errors/app_exception.dart';
import 'package:aman_senior_mobile/core/session/user_role.dart';
import 'package:aman_senior_mobile/features/appointments/data/appointment_repository_mock.dart';
import 'package:aman_senior_mobile/features/assistance/data/assistance_repository_mock.dart';
import 'package:aman_senior_mobile/features/auth/domain/app_user.dart';
import 'package:aman_senior_mobile/features/checkins/data/checkin_repository_mock.dart';
import 'package:aman_senior_mobile/features/dashboard/data/dashboard_repository_mock.dart';
import 'package:aman_senior_mobile/features/dashboard/domain/dashboard.dart';
import 'package:aman_senior_mobile/features/links/data/links_repository_mock.dart';
import 'package:aman_senior_mobile/features/links/domain/care_link.dart';
import 'package:aman_senior_mobile/features/medications/data/intake_repository_mock.dart';
import 'package:flutter_test/flutter_test.dart';

const khadija = AppUser(
  id: 'u-khadija',
  fullName: 'Khadija Alaoui',
  role: UserRole.senior,
);
const youssef = AppUser(
  id: 'u-youssef',
  fullName: 'Youssef Alaoui',
  role: UserRole.caregiver,
);

Matcher _http(int code) => throwsA(
  isA<AppException>().having((e) => e.statusCode, 'statusCode', code),
);

void main() {
  DateTime now() => DateTime(2027, 1, 12, 14, 0);
  late AppUser? me;
  late LinksRepositoryMock links;
  late DashboardRepositoryMock dashboard;

  setUp(() {
    me = youssef;
    const zero = Duration.zero;
    links = LinksRepositoryMock(now: now, currentUser: () => me, delay: zero);
    dashboard = DashboardRepositoryMock(
      now: now,
      currentUser: () => me,
      links: links,
      checkins: CheckinRepositoryMock(
        now: now,
        currentSeniorId: () => me?.id,
        delay: zero,
      ),
      intakes: IntakeRepositoryMock(now: now, delay: zero),
      appointments: AppointmentRepositoryMock(now: now, delay: zero),
      assistance: AssistanceRepositoryMock(now: now, delay: zero),
      delay: zero,
    );
  });

  test('Youssef voit seulement les sections autorisées (F5.4)', () async {
    final d = await dashboard.getDashboard('u-khadija');
    expect(d.senior.fullName, 'Khadija Alaoui');
    expect(d.todayCheckin, isNotNull);
    expect(
      d.todayCheckin!.confirmed,
      isFalse,
    ); // pas encore confirmé aujourd'hui
    expect(d.nextIntakes!.length, 4);
    expect(d.nextAppointments, isNull); // non autorisé : masqué
    expect(d.openRequests!.length, 3); // la demande terminée est exclue
    expect(d.isEmpty, isFalse);
  });

  test('quand Khadija autorise les rendez-vous, ils apparaissent', () async {
    me = khadija;
    final link = (await links.getLinks()).single;
    await links.updatePermissions(link.id, [
      for (final s in PermissionScope.values)
        Permission(
          scope: s,
          canRead: s != PermissionScope.medications,
          canWrite: false,
        ),
    ]);

    me = youssef;
    final d = await dashboard.getDashboard('u-khadija');
    expect(d.nextAppointments!.length, 2);
    expect(d.nextIntakes, isNull); // retiré à son tour
  });

  test('aucune section partagée : le tableau est vide', () async {
    me = khadija;
    final link = (await links.getLinks()).single;
    await links.updatePermissions(link.id, [
      for (final s in PermissionScope.values)
        Permission(scope: s, canRead: false, canWrite: false),
    ]);
    me = youssef;
    expect((await dashboard.getDashboard('u-khadija')).isEmpty, isTrue);
  });

  test(
    'accès refusé : 403 sans association, après retrait, ou pour un senior',
    () async {
      await expectLater(dashboard.getDashboard('u-autre'), _http(403));

      me = khadija;
      await expectLater(dashboard.getDashboard('u-khadija'), _http(403));

      final link = (await links.getLinks()).single;
      await links.deleteLink(link.id);
      me = youssef;
      await expectLater(dashboard.getDashboard('u-khadija'), _http(403));
    },
  );

  test('Dashboard.fromJson : les sections absentes valent null', () {
    final d = Dashboard.fromJson({
      'senior': {
        'id': 'u1',
        'fullName': 'Khadija Alaoui',
        'phone': '0612345678',
      },
      'todayCheckin': {
        'confirmed': true,
        'confirmedAt': '2027-01-12T07:45:00Z',
      },
      'nextIntakes': [],
      'nextAppointments': null,
      'openRequests': null,
    });
    expect(d.todayCheckin!.confirmed, isTrue);
    expect(d.nextIntakes, isEmpty);
    expect(d.nextAppointments, isNull);
    expect(d.openRequests, isNull);
  });
}
