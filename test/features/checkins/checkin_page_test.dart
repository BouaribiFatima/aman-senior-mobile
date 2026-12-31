import 'package:aman_senior_mobile/features/checkins/data/checkin_repository_mock.dart';
import 'package:aman_senior_mobile/features/checkins/presentation/checkin_page.dart';
import 'package:aman_senior_mobile/features/checkins/presentation/checkin_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

CheckinRepositoryMock _repo(Duration delay) => CheckinRepositoryMock(
  now: () => DateTime(2027, 1, 12, 9, 0),
  currentSeniorId: () => 'u-khadija',
  delay: delay,
);

Widget _app(CheckinRepositoryMock repo) => ProviderScope(
  overrides: [checkinRepositoryProvider.overrideWithValue(repo)],
  child: const MaterialApp(home: CheckinPage()),
);

void main() {
  testWidgets('« Confirmé » n’apparaît qu’après la réponse du serveur', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_repo(const Duration(milliseconds: 300))));
    await tester.pumpAndSettle();

    expect(find.text('Je vais bien'), findsOneWidget);

    await tester.tap(find.text('Je vais bien'));
    await tester.pump(); // la requête est partie
    expect(find.textContaining('Confirmé'), findsNothing);
    expect(find.textContaining('Merci'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle(); // le serveur a répondu
    expect(find.text('Merci ! C’est noté.'), findsOneWidget);
    expect(find.textContaining('Confirmé à'), findsOneWidget);
  });

  testWidgets('déjà confirmé ailleurs : « C’est déjà noté. »', (tester) async {
    final repo = _repo(Duration.zero);
    await tester.runAsync(() => repo.confirmToday()); // autre téléphone

    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Je vais bien'));
    await tester.pumpAndSettle();

    expect(find.text('C’est déjà noté.'), findsOneWidget);
  });
}
