import 'package:aman_senior_mobile/core/clock.dart';
import 'package:aman_senior_mobile/core/session/session.dart';
import 'package:aman_senior_mobile/features/auth/domain/app_user.dart';
import 'package:aman_senior_mobile/features/links/data/links_repository_mock.dart';
import 'package:aman_senior_mobile/features/links/presentation/enter_code_page.dart';
import 'package:aman_senior_mobile/features/links/presentation/links_page.dart';
import 'package:aman_senior_mobile/features/links/presentation/links_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _khadija = AppUser(
  id: 'u-khadija',
  fullName: 'Khadija Alaoui',
  role: UserRole.senior,
);
const _sara = AppUser(
  id: 'u-sara',
  fullName: 'Sara Bennani',
  role: UserRole.caregiver,
);

class _FakeSession extends SessionNotifier {
  _FakeSession(this._user);
  final AppUser _user;
  @override
  Session? build() => Session(user: _user);
}

DateTime _now() => DateTime(2027, 1, 12, 14, 0);

Widget _app({
  required AppUser user,
  required LinksRepositoryMock repo,
  required Widget home,
}) => ProviderScope(
  overrides: [
    sessionProvider.overrideWith(() => _FakeSession(user)),
    clockProvider.overrideWithValue(_now),
    linksRepositoryProvider.overrideWithValue(repo),
  ],
  child: MaterialApp(home: home),
);

void main() {
  testWidgets('« Mes proches » montre Youssef et ce qu’il voit', (
    tester,
  ) async {
    final repo = LinksRepositoryMock(
      now: _now,
      currentUser: () => _khadija,
      delay: Duration.zero,
    );
    await tester.pumpWidget(
      _app(user: _khadija, repo: repo, home: const LinksPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Youssef Alaoui'), findsOneWidget);
    expect(
      find.text(
        'Voit : Médicaments, Confirmations de bien-être, Demandes d’aide',
      ),
      findsOneWidget,
    );
    expect(find.text('Modifier les autorisations'), findsOneWidget);
  });

  testWidgets('code inexistant : message d’erreur', (tester) async {
    final repo = LinksRepositoryMock(
      now: _now,
      currentUser: () => _sara,
      delay: Duration.zero,
    );
    await tester.pumpWidget(
      _app(user: _sara, repo: repo, home: const EnterCodePage()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '000000');
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();

    expect(find.text('Code invalide ou déjà utilisé.'), findsOneWidget);
  });

  testWidgets('bon code : « Demande envoyée »', (tester) async {
    var current = _khadija;
    final repo = LinksRepositoryMock(
      now: _now,
      currentUser: () => current,
      delay: Duration.zero,
      codeGenerator: () => '483920',
    );
    await tester.runAsync(() => repo.createInvitation()); // côté senior
    current = _sara; // on passe côté proche

    await tester.pumpWidget(
      _app(user: _sara, repo: repo, home: const EnterCodePage()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '483920');
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();

    expect(find.text('Demande envoyée'), findsOneWidget);
  });
}
