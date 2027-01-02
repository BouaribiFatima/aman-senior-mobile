import 'package:aman_senior_mobile/core/clock.dart';
import 'package:aman_senior_mobile/core/session/session.dart';
import 'package:aman_senior_mobile/features/appointments/data/appointment_repository_mock.dart';
import 'package:aman_senior_mobile/features/assistance/data/assistance_repository_mock.dart';
import 'package:aman_senior_mobile/features/auth/domain/app_user.dart';
import 'package:aman_senior_mobile/features/checkins/data/checkin_repository_mock.dart';
import 'package:aman_senior_mobile/features/dashboard/data/dashboard_repository_mock.dart';
import 'package:aman_senior_mobile/features/dashboard/presentation/dashboard_page.dart';
import 'package:aman_senior_mobile/features/dashboard/presentation/dashboard_providers.dart';
import 'package:aman_senior_mobile/features/links/data/links_repository_mock.dart';
import 'package:aman_senior_mobile/features/medications/data/intake_repository_mock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _youssef = AppUser(
  id: 'u-youssef',
  fullName: 'Youssef Alaoui',
  role: UserRole.caregiver,
);

class _FakeSession extends SessionNotifier {
  @override
  Session? build() => const Session(user: _youssef);
}

DateTime _now() => DateTime(2027, 1, 12, 14, 0);

DashboardRepositoryMock _repo(AppUser? Function() user) {
  const zero = Duration.zero;
  return DashboardRepositoryMock(
    now: _now,
    currentUser: user,
    links: LinksRepositoryMock(now: _now, currentUser: user, delay: zero),
    checkins: CheckinRepositoryMock(
      now: _now,
      currentSeniorId: () => user()?.id,
      delay: zero,
    ),
    intakes: IntakeRepositoryMock(now: _now, delay: zero),
    appointments: AppointmentRepositoryMock(now: _now, delay: zero),
    assistance: AssistanceRepositoryMock(now: _now, delay: zero),
    delay: zero,
  );
}

Widget _app(String seniorId) => ProviderScope(
  overrides: [
    sessionProvider.overrideWith(_FakeSession.new),
    clockProvider.overrideWithValue(_now),
    dashboardRepositoryProvider.overrideWithValue(_repo(() => _youssef)),
  ],
  child: MaterialApp(home: DashboardPage(seniorId: seniorId)),
);

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('la section « rendez-vous » n’est pas affichée (F5.4)', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app('u-khadija'));
    await tester.pumpAndSettle();

    expect(find.text('Khadija Alaoui'), findsOneWidget); // barre du haut
    expect(
      find.text('Pas encore de confirmation aujourd’hui.'),
      findsOneWidget,
    );
    expect(find.text('Prises du jour'), findsOneWidget);
    expect(find.text('Demandes d’aide ouvertes'), findsOneWidget);
    expect(find.text('Prochains rendez-vous'), findsNothing);
    expect(find.text('Manquée : cette prise est terminée'), findsOneWidget);
    expect(
      find.textContaining('Prise en charge par Youssef Alaoui'),
      findsOneWidget,
    );
  });

  testWidgets('senior non suivi : message clair et retour possible', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app('u-autre'));
    await tester.pumpAndSettle();

    expect(
      find.text('Vous n’avez pas accès à ces informations.'),
      findsOneWidget,
    );
    expect(find.text('Retour à mes seniors'), findsOneWidget);
  });
}
