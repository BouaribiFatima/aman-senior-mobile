import 'package:aman_senior_mobile/core/errors/app_exception.dart';
import 'package:aman_senior_mobile/core/session/user_role.dart';
import 'package:aman_senior_mobile/features/auth/domain/app_user.dart';
import 'package:aman_senior_mobile/features/links/data/links_repository_mock.dart';
import 'package:aman_senior_mobile/features/links/domain/care_link.dart';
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
const sara = AppUser(
  id: 'u-sara',
  fullName: 'Sara Bennani',
  phone: '0611111111',
  role: UserRole.caregiver,
);
const autreSenior = AppUser(
  id: 'u-autre',
  fullName: 'Autre Senior',
  role: UserRole.senior,
);

Matcher _http(int code) => throwsA(
  isA<AppException>().having((e) => e.statusCode, 'statusCode', code),
);

List<Permission> _perms({PermissionScope? read, PermissionScope? write}) => [
  for (final s in PermissionScope.values)
    Permission(
      scope: s,
      canRead: s == read || s == write,
      canWrite: s == write,
    ),
];

void main() {
  late DateTime current;
  late AppUser? me;
  late LinksRepositoryMock repo;

  setUp(() {
    current = DateTime(2027, 1, 12, 14, 0);
    me = khadija;
    repo = LinksRepositoryMock(
      now: () => current,
      currentUser: () => me,
      delay: Duration.zero,
      codeGenerator: () => '483920',
    );
  });

  test('consentement : aucun droit avant l’acceptation du senior', () async {
    final invitation = await repo.createInvitation();
    expect(invitation.code, '483920');
    expect(
      invitation.expiresAt,
      current.toUtc().add(const Duration(hours: 24)),
    );

    me = sara;
    final result = await repo.acceptCode('483920');
    expect(result.status, LinkStatus.pending);

    final saraLinks = await repo.getLinks();
    expect(saraLinks.single.status, LinkStatus.pending);
    expect(
      saraLinks.single.permissions.every((p) => !p.canRead && !p.canWrite),
      isTrue,
    );

    me = khadija;
    final awaiting = (await repo.getLinks())
        .where((l) => l.awaitsSeniorDecision)
        .single;
    expect(awaiting.caregiver!.fullName, 'Sara Bennani');

    final accepted = await repo.acceptLink(
      result.linkId,
      _perms(read: PermissionScope.medications),
    );
    expect(accepted.status, LinkStatus.active);
    expect(accepted.permissionFor(PermissionScope.medications).canRead, isTrue);
    expect(accepted.permissionFor(PermissionScope.checkins).canRead, isFalse);
  });

  test('le code est à usage unique', () async {
    await repo.createInvitation();
    me = sara;
    await repo.acceptCode('483920');
    me = youssef;
    await expectLater(repo.acceptCode('483920'), _http(400));
  });

  test('code invalide : 400 ; code expiré : 410', () async {
    await repo.createInvitation();
    me = sara;
    await expectLater(repo.acceptCode('abc'), _http(400));
    await expectLater(repo.acceptCode('000000'), _http(400));
    current = current.add(const Duration(hours: 25));
    await expectLater(repo.acceptCode('483920'), _http(410));
  });

  test('chaque rôle ne fait que son travail : 403', () async {
    me = youssef;
    await expectLater(repo.createInvitation(), _http(403));
    me = khadija;
    await expectLater(repo.acceptCode('483920'), _http(403));
  });

  test('déjà associé : 409', () async {
    await repo.createInvitation();
    me = youssef; // Youssef suit déjà Khadija
    await expectLater(repo.acceptCode('483920'), _http(409));
  });

  test('autorisations invalides : 400', () async {
    final links = await repo.getLinks();
    final id = links.single.id;
    final writeWithoutRead = [
      for (final s in PermissionScope.values)
        Permission(
          scope: s,
          canRead: false,
          canWrite: s == PermissionScope.requests,
        ),
    ];
    await expectLater(repo.updatePermissions(id, writeWithoutRead), _http(400));
    await expectLater(
      repo.updatePermissions(id, _perms().take(3).toList()),
      _http(400),
    );
  });

  test('modifier puis retirer un proche', () async {
    final id = (await repo.getLinks()).single.id;
    final updated = await repo.updatePermissions(
      id,
      _perms(write: PermissionScope.appointments),
    );
    expect(
      updated.permissionFor(PermissionScope.appointments).canWrite,
      isTrue,
    );

    await repo.deleteLink(id);
    expect(await repo.getLinks(), isEmpty);
    me = youssef;
    expect(await repo.getLinks(), isEmpty); // le proche perd aussi l'accès
  });

  test(
    'un autre senior ne peut pas toucher à cette association : 404',
    () async {
      final id = (await repo.getLinks()).single.id;
      me = autreSenior;
      await expectLater(repo.deleteLink(id), _http(404));
      await expectLater(repo.updatePermissions(id, _perms()), _http(404));
    },
  );

  test('une invitation non utilisée disparaît quand le code expire', () async {
    await repo.createInvitation();
    expect((await repo.getLinks()).length, 2);
    current = current.add(const Duration(hours: 25));
    expect((await repo.getLinks()).length, 1);
  });

  test('CareLink.fromJson lit l’exemple du contrat d’API', () {
    final link = CareLink.fromJson({
      'id': 'uuid',
      'status': 'ACTIVE',
      'senior': {
        'id': 'u1',
        'fullName': 'Khadija Alaoui',
        'phone': '0612345678',
      },
      'caregiver': {
        'id': 'u2',
        'fullName': 'Youssef Alaoui',
        'phone': '0698765432',
      },
      'permissions': [
        {'scope': 'MEDICATIONS', 'canRead': true, 'canWrite': false},
      ],
    });
    expect(link.status, LinkStatus.active);
    expect(link.visibleSummary, 'Voit : Médicaments');
    expect(link.permissionFor(PermissionScope.requests).canRead, isFalse);
  });
}
