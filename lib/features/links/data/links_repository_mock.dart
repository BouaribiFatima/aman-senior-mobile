import 'dart:math';
import '../../../core/clock.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/session/user_role.dart';
import '../../auth/domain/app_user.dart';
import '../domain/care_link.dart';
import '../domain/links_repository.dart';

class _Record {
  _Record({
    required this.id,
    required this.status,
    required this.senior,
    this.caregiver,
    required this.permissions,
    this.inviteExpiresAt,
  });

  final String id;
  LinkStatus status;
  final LinkPerson senior;
  LinkPerson? caregiver;
  List<Permission> permissions;
  DateTime? inviteExpiresAt; // tant que le code n'a pas été utilisé

  CareLink toLink() => CareLink(
    id: id,
    status: status,
    senior: senior,
    caregiver: caregiver,
    permissions: List.unmodifiable(permissions),
  );
}

class LinksRepositoryMock implements LinksRepository {
  LinksRepositoryMock({
    required this.now,
    required this.currentUser,
    this.delay = const Duration(milliseconds: 450),
    String Function()? codeGenerator,
  }) : _codeGenerator = codeGenerator ?? _randomCode {
    _seed();
  }

  static String _randomCode() => (100000 + Random().nextInt(900000)).toString();

  final Now now;
  final AppUser? Function() currentUser;
  final Duration delay;
  final String Function() _codeGenerator;

  final List<_Record> _records = [];
  final Map<String, ({String linkId, DateTime expiresAt})> _invites = {};
  int _next = 2;

  /// Guide, section 8 : association ACTIVE entre Khadija et Youssef, MEDICATIONS
  /// et CHECKINS en lecture seule, REQUESTS en lecture-écriture.
  void _seed() {
    _records.add(
      _Record(
        id: 'lk-1',
        status: LinkStatus.active,
        senior: const LinkPerson(
          id: 'u-khadija',
          fullName: 'Khadija Alaoui',
          phone: '0612345678',
        ),
        caregiver: const LinkPerson(
          id: 'u-youssef',
          fullName: 'Youssef Alaoui',
          phone: '0698765432',
        ),
        permissions: const [
          Permission(
            scope: PermissionScope.medications,
            canRead: true,
            canWrite: false,
          ),
          Permission(
            scope: PermissionScope.appointments,
            canRead: false,
            canWrite: false,
          ),
          Permission(
            scope: PermissionScope.checkins,
            canRead: true,
            canWrite: false,
          ),
          Permission(
            scope: PermissionScope.requests,
            canRead: true,
            canWrite: true,
          ),
        ],
      ),
    );
  }

  AppUser _me() {
    final u = currentUser();
    if (u == null) {
      throw const AppException(
        'Session expirée. Reconnectez-vous.',
        statusCode: 401,
      );
    }
    return u;
  }

  _Record _owned(String id, AppUser me) {
    if (me.role != UserRole.senior) {
      throw const AppException(
        'Seul le senior peut faire cela.',
        statusCode: 403,
      );
    }
    final i = _records.indexWhere(
      (r) =>
          r.id == id && r.senior.id == me.id && r.status != LinkStatus.revoked,
    );
    if (i < 0) {
      throw const AppException('Association introuvable.', statusCode: 404);
    }
    return _records[i];
  }

  void _validate(List<Permission> permissions) {
    final scopes = permissions.map((p) => p.scope).toSet();
    final complete =
        permissions.length == PermissionScope.values.length &&
        scopes.length == PermissionScope.values.length;
    final coherent = permissions.every((p) => !p.canWrite || p.canRead);
    if (!complete || !coherent) {
      throw const AppException('Autorisations invalides.', statusCode: 400);
    }
  }

  List<Permission> _sorted(List<Permission> permissions) => [
    for (final s in PermissionScope.values)
      permissions.firstWhere((p) => p.scope == s),
  ];

  @override
  Future<Invitation> createInvitation() async {
    await Future.delayed(delay);
    final me = _me();
    if (me.role != UserRole.senior) {
      throw const AppException(
        'Seuls les seniors peuvent inviter un proche.',
        statusCode: 403,
      );
    }
    String? code;
    for (var i = 0; i < 20 && code == null; i++) {
      final c = _codeGenerator();
      if (!_invites.containsKey(c)) code = c;
    }
    if (code == null) {
      throw const AppException(
        'Impossible de créer un code. Réessayez.',
        statusCode: 409,
      );
    }
    final expiresAt = now().toUtc().add(const Duration(hours: 24));
    final id = 'lk-${_next++}';
    _records.add(
      _Record(
        id: id,
        status: LinkStatus.pending,
        senior: LinkPerson(id: me.id, fullName: me.fullName, phone: me.phone),
        permissions: emptyPermissions(),
        inviteExpiresAt: expiresAt,
      ),
    );
    _invites[code] = (linkId: id, expiresAt: expiresAt);
    return Invitation(linkId: id, code: code, expiresAt: expiresAt);
  }

  @override
  Future<AcceptCodeResult> acceptCode(String code) async {
    await Future.delayed(delay);
    final me = _me();
    if (me.role != UserRole.caregiver) {
      throw const AppException(
        'Seuls les proches peuvent saisir un code.',
        statusCode: 403,
      );
    }
    final clean = code.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(clean)) {
      throw const AppException('Le code comporte 6 chiffres.', statusCode: 400);
    }
    final invite = _invites[clean];
    if (invite == null) {
      throw const AppException(
        'Code invalide ou déjà utilisé.',
        statusCode: 400,
      );
    }
    if (!now().toUtc().isBefore(invite.expiresAt)) {
      throw const AppException(
        'Ce code a expiré. Demandez-en un nouveau.',
        statusCode: 410,
      );
    }
    final record = _records.firstWhere((r) => r.id == invite.linkId);
    final duplicate = _records.any(
      (r) =>
          r.senior.id == record.senior.id &&
          r.caregiver?.id == me.id &&
          r.status != LinkStatus.revoked,
    );
    if (duplicate) {
      throw const AppException(
        'Vous suivez déjà cette personne, ou une demande est en cours.',
        statusCode: 409,
      );
    }
    record.caregiver = LinkPerson(
      id: me.id,
      fullName: me.fullName,
      phone: me.phone,
    );
    record.inviteExpiresAt = null;
    _invites.remove(clean); // usage unique
    return AcceptCodeResult(linkId: record.id, status: LinkStatus.pending);
  }

  @override
  Future<List<CareLink>> getLinks() async {
    await Future.delayed(delay);
    final me = _me();
    final t = now().toUtc();
    return _records
        .where((r) => r.status != LinkStatus.revoked)
        // une invitation dont le code a expiré sans être utilisé disparaît
        .where(
          (r) =>
              r.caregiver != null ||
              (r.inviteExpiresAt != null && t.isBefore(r.inviteExpiresAt!)),
        )
        .where(
          (r) => me.role == UserRole.senior
              ? r.senior.id == me.id
              : r.caregiver?.id == me.id,
        )
        .map((r) => r.toLink())
        .toList();
  }

  @override
  Future<CareLink> acceptLink(
    String linkId,
    List<Permission> permissions,
  ) async {
    await Future.delayed(delay);
    final record = _owned(linkId, _me());
    _validate(permissions);
    if (record.status != LinkStatus.pending || record.caregiver == null) {
      throw const AppException(
        'Cette demande n’est plus disponible.',
        statusCode: 409,
      );
    }
    record.permissions = _sorted(permissions);
    record.status = LinkStatus.active;
    return record.toLink();
  }

  @override
  Future<CareLink> updatePermissions(
    String linkId,
    List<Permission> permissions,
  ) async {
    await Future.delayed(delay);
    final record = _owned(linkId, _me());
    _validate(permissions);
    if (record.status != LinkStatus.active) {
      throw const AppException(
        'Cette association n’est pas active.',
        statusCode: 409,
      );
    }
    record.permissions = _sorted(permissions);
    return record.toLink();
  }

  @override
  Future<void> deleteLink(String linkId) async {
    await Future.delayed(delay);
    final record = _owned(linkId, _me());
    record.status = LinkStatus.revoked;
  }
}
