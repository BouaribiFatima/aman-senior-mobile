import '../../../core/session/user_role.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    required this.role,
    this.language = 'fr',
    this.timezone = 'Africa/Casablanca',
    this.fontScale = 1.0,
    this.checkinDeadline,
  });

  final String id;
  final String fullName;
  final String? email;
  final String? phone;
  final UserRole role;
  final String language;
  final String timezone;
  final double fontScale;
  final String? checkinDeadline; // "HH:mm", seulement pour les seniors

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    role: _roleFromJson(json['role'] as String),
    language: json['language'] as String? ?? 'fr',
    timezone: json['timezone'] as String? ?? 'Africa/Casablanca',
    fontScale: (json['fontScale'] as num?)?.toDouble() ?? 1.0,
    checkinDeadline: json['checkinDeadline'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'role': role == UserRole.senior ? 'SENIOR' : 'CAREGIVER',
    'language': language,
    'timezone': timezone,
    'fontScale': fontScale,
    'checkinDeadline': checkinDeadline,
  };

  static UserRole _roleFromJson(String value) {
    switch (value) {
      case 'SENIOR':
        return UserRole.senior;
      case 'CAREGIVER':
        return UserRole.caregiver;
      default:
        throw FormatException('Rôle inconnu : $value');
    }
  }
}
