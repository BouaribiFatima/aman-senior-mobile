import 'package:aman_senior_mobile/core/errors/app_exception.dart';
import 'package:aman_senior_mobile/core/session/session.dart';
import 'package:aman_senior_mobile/features/auth/data/auth_repository_mock.dart';
import 'package:aman_senior_mobile/features/auth/domain/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AuthRepositoryMock repo;
  setUp(() => repo = AuthRepositoryMock(delay: Duration.zero));

  test('connexion de Khadija par e-mail', () async {
    final r = await repo.login('khadija@example.ma', 'Test1234!');
    expect(r.user.role, UserRole.senior);
    expect(r.user.fullName, 'Khadija Alaoui');
    expect(r.expiresIn, 900);
  });

  test('connexion de Youssef par téléphone', () async {
    final r = await repo.login('0698765432', 'Test1234!');
    expect(r.user.role, UserRole.caregiver);
  });

  test('mauvais mot de passe : 401', () async {
    await expectLater(
      repo.login('khadija@example.ma', 'faux'),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 401),
      ),
    );
  });

  test(
    'inscription avec mot de passe trop court : 400 et fieldErrors',
    () async {
      await expectLater(
        repo.register(
          fullName: 'Test',
          email: 'nouveau@example.ma',
          password: 'court',
          role: UserRole.senior,
        ),
        throwsA(
          isA<AppException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.fieldErrors['password'], 'password', isNotNull),
        ),
      );
    },
  );

  test('inscription avec identifiant déjà pris : 409', () async {
    await expectLater(
      repo.register(
        fullName: 'Autre',
        email: 'khadija@example.ma',
        password: 'Motdepasse1!',
        role: UserRole.caregiver,
      ),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 409),
      ),
    );
  });

  test('le jeton de rafraîchissement tourne et ne sert qu\'une fois', () async {
    final r = await repo.login('khadija@example.ma', 'Test1234!');
    final pair = await repo.refresh(r.refreshToken);
    expect(pair.refreshToken, isNot(r.refreshToken));
    await expectLater(
      repo.refresh(r.refreshToken),
      throwsA(
        isA<AppException>().having((e) => e.statusCode, 'statusCode', 401),
      ),
    );
  });

  test('mot de passe oublié puis réinitialisation', () async {
    await repo.forgotPassword('khadija@example.ma');
    await repo.resetPassword(
      code: AuthRepositoryMock.demoResetCode,
      newPassword: 'NouveauMdp1!',
    );
    final r = await repo.login('khadija@example.ma', 'NouveauMdp1!');
    expect(r.user.id, 'u-khadija');
  });

  test('AppUser.fromJson lit l\'exemple du contrat d\'API', () {
    final user = AppUser.fromJson({
      'id': 'uuid',
      'fullName': 'Khadija Alaoui',
      'email': 'khadija@example.ma',
      'phone': null,
      'role': 'SENIOR',
      'language': 'fr',
      'timezone': 'Africa/Casablanca',
      'fontScale': 1.0,
      'checkinDeadline': '12:00',
    });
    expect(user.role, UserRole.senior);
    expect(user.checkinDeadline, '12:00');
    expect(user.phone, isNull);
  });
}
