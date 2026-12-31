import 'package:aman_senior_mobile/core/session/session.dart';
import 'package:aman_senior_mobile/core/storage/token_storage.dart';
import 'package:aman_senior_mobile/features/auth/data/auth_repository_mock.dart';
import 'package:aman_senior_mobile/features/auth/domain/app_user.dart';
import 'package:aman_senior_mobile/features/auth/presentation/auth_providers.dart';
import 'package:aman_senior_mobile/features/auth/presentation/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class InMemoryTokenStorage extends TokenStorage {
  SavedSession? _saved;

  @override
  Future<void> save({
    required AppUser user,
    required String accessToken,
    required String refreshToken,
  }) async {
    _saved = SavedSession(
      user: user,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  @override
  Future<SavedSession?> read() async => _saved;

  @override
  Future<void> clear() async => _saved = null;
}

Widget _app() => ProviderScope(
  overrides: [
    authRepositoryProvider.overrideWithValue(
      AuthRepositoryMock(delay: Duration.zero),
    ),
    tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
  ],
  child: const MaterialApp(home: LoginPage()),
);

Future<void> _fillAndSubmit(WidgetTester tester, String id, String pwd) async {
  await tester.enterText(find.byType(TextFormField).at(0), id);
  await tester.enterText(find.byType(TextFormField).at(1), pwd);
  final button = find.widgetWithText(FilledButton, 'Se connecter');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mauvais mot de passe : message d’erreur, pas de session', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await _fillAndSubmit(tester, 'khadija@example.ma', 'faux');

    expect(find.text('Identifiant ou mot de passe incorrect.'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LoginPage)),
    );
    expect(container.read(sessionProvider), isNull);
  });

  testWidgets('bon mot de passe : la session du senior est ouverte', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await _fillAndSubmit(tester, 'khadija@example.ma', 'Test1234!');

    final container = ProviderScope.containerOf(
      tester.element(find.byType(LoginPage)),
    );
    final session = container.read(sessionProvider);
    expect(session, isNotNull);
    expect(session!.role, UserRole.senior);
  });
}
