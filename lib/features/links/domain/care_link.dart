enum PermissionScope {
  medications('MEDICATIONS', 'Médicaments'),
  appointments('APPOINTMENTS', 'Rendez-vous'),
  checkins('CHECKINS', 'Confirmations de bien-être'),
  requests('REQUESTS', 'Demandes d’aide');

  const PermissionScope(this.json, this.label);
  final String json;
  final String label;

  static PermissionScope fromJson(String value) =>
      PermissionScope.values.firstWhere(
        (s) => s.json == value,
        orElse: () => throw FormatException('Portée inconnue : $value'),
      );
}

class Permission {
  const Permission({
    required this.scope,
    required this.canRead,
    required this.canWrite,
  });

  final PermissionScope scope;
  final bool canRead;
  final bool canWrite;

  factory Permission.fromJson(Map<String, dynamic> json) => Permission(
    scope: PermissionScope.fromJson(json['scope'] as String),
    canRead: json['canRead'] as bool,
    canWrite: json['canWrite'] as bool,
  );

  Map<String, dynamic> toJson() => {
    'scope': scope.json,
    'canRead': canRead,
    'canWrite': canWrite,
  };
}

List<Permission> emptyPermissions() => [
  for (final s in PermissionScope.values)
    Permission(scope: s, canRead: false, canWrite: false),
];

enum LinkStatus {
  pending('PENDING'),
  active('ACTIVE'),
  revoked('REVOKED');

  const LinkStatus(this.json);
  final String json;

  static LinkStatus fromJson(String value) => LinkStatus.values.firstWhere(
    (s) => s.json == value,
    orElse: () =>
        throw FormatException('Statut d’association inconnu : $value'),
  );
}

class LinkPerson {
  const LinkPerson({required this.id, required this.fullName, this.phone});
  final String id;
  final String fullName;
  final String? phone;

  factory LinkPerson.fromJson(Map<String, dynamic> json) => LinkPerson(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    phone: json['phone'] as String?,
  );
}

class CareLink {
  const CareLink({
    required this.id,
    required this.status,
    required this.senior,
    this.caregiver, // null tant que le proche n'a pas saisi le code
    required this.permissions,
  });

  final String id;
  final LinkStatus status;
  final LinkPerson senior;
  final LinkPerson? caregiver;
  final List<Permission> permissions;

  /// Le proche a saisi le code : le senior doit décider.
  bool get awaitsSeniorDecision =>
      status == LinkStatus.pending && caregiver != null;

  Permission permissionFor(PermissionScope scope) => permissions.firstWhere(
    (p) => p.scope == scope,
    orElse: () => Permission(scope: scope, canRead: false, canWrite: false),
  );

  String get visibleSummary {
    final visible = permissions
        .where((p) => p.canRead)
        .map((p) => p.scope.label)
        .toList();
    return visible.isEmpty
        ? 'Ne voit rien pour le moment'
        : 'Voit : ${visible.join(', ')}';
  }

  factory CareLink.fromJson(Map<String, dynamic> json) => CareLink(
    id: json['id'] as String,
    status: LinkStatus.fromJson(json['status'] as String),
    senior: LinkPerson.fromJson(json['senior'] as Map<String, dynamic>),
    caregiver: json['caregiver'] == null
        ? null
        : LinkPerson.fromJson(json['caregiver'] as Map<String, dynamic>),
    permissions: [
      for (final p in json['permissions'] as List)
        Permission.fromJson(p as Map<String, dynamic>),
    ],
  );
}

/// Réponse de POST /links/invitations.
class Invitation {
  const Invitation({
    required this.linkId,
    required this.code,
    required this.expiresAt,
  });
  final String linkId;
  final String code;
  final DateTime expiresAt; // UTC
}

/// Réponse de POST /links/accept-code.
class AcceptCodeResult {
  const AcceptCodeResult({required this.linkId, required this.status});
  final String linkId;
  final LinkStatus status;
}
