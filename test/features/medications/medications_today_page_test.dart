import 'package:aman_senior_mobile/core/clock.dart';
import 'package:aman_senior_mobile/core/session/session.dart';
import 'package:aman_senior_mobile/features/auth/domain/app_user.dart';
import 'package:aman_senior_mobile/features/medications/data/intake_repository_mock.dart';
import 'package:aman_senior_mobile/features/medications/presentation/intake_providers.dart';
import 'package:aman_senior_mobile/features/medications/presentation/medications_today_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSession extends SessionNotifier {
  @override
  Session? build() => const Session(
    user: AppUser(
      id: 'u-khadija',
      fullName: 'Khadija Alaoui',
      role: UserRole.senior,
    ),
  );
}

DateTime _now() => DateTime(2027, 1, 12, 14, 0);

Widget _app() => ProviderScope(
  overrides: [
    sessionProvider.overrideWith(_FakeSession.new),
    clockProvider.overrideWithValue(_now),
    intakeRepositoryProvider.overrideWithValue(
      IntakeRepositoryMock(now: _now, delay: Duration.zero),
    ),
  ],
  child: const MaterialApp(home: MedicationsTodayPage()),
);

/// Écran virtuel assez haut pour que les 4 cartes soient construites.
void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _close(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink()); // arrête le minuteur de la page

void main() {
  testWidgets('affiche les quatre états avec texte et icône', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Metformine'), findsNWidgets(2));
    expect(find.text('Amlodipine'), findsOneWidget);
    expect(find.textContaining('Pris à'), findsOneWidget);
    expect(find.text('Manquée : cette prise est terminée'), findsOneWidget);
    expect(find.text('Reportée (1 sur 2)'), findsOneWidget);
    expect(find.text('À prendre à 17:00'), findsOneWidget);
    // Seule la prise reportée (13:55) est à prendre maintenant.
    expect(find.text('Pris'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('« Pris » : le statut change après la réponse', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pris'));
    await tester.pumpAndSettle();

    expect(find.text('Pris'), findsNothing); // plus de bouton
    expect(find.text('Pris à 14:00'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('deuxième report : le bouton disparaît', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reporter de 15 minutes'));
    await tester.pumpAndSettle();

    expect(find.text('Reportée (2 sur 2)'), findsOneWidget);
    expect(find.text('Reporter de 15 minutes'), findsNothing);
    expect(find.text('Vous avez déjà reporté 2 fois.'), findsOneWidget);
    await _close(tester);
  });
}
