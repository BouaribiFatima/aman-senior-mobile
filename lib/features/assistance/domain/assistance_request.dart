import '../../links/domain/care_link.dart';

enum RequestType {
  groceries('GROCERIES', 'Courses'),
  call('CALL', 'Un appel'),
  visit('VISIT', 'Une visite'),
  transport('TRANSPORT', 'Un transport'),
  other('OTHER', 'Autre');

  const RequestType(this.json, this.label);
  final String json;
  final String label;

  static RequestType fromJson(String value) => RequestType.values.firstWhere(
    (t) => t.json == value,
    orElse: () => throw FormatException('Type de demande inconnu : $value'),
  );
}

enum RequestStatus {
  sent('SENT', 'Envoyée'),
  seen('SEEN', 'Vue'),
  accepted('ACCEPTED', 'Prise en charge'),
  done('DONE', 'Terminée');

  const RequestStatus(this.json, this.label);
  final String json;
  final String label;

  static RequestStatus fromJson(String value) =>
      RequestStatus.values.firstWhere(
        (s) => s.json == value,
        orElse: () =>
            throw FormatException('Statut de demande inconnu : $value'),
      );
}

class AssistanceRequest {
  const AssistanceRequest({
    required this.id,
    required this.seniorId,
    required this.seniorName,
    required this.type,
    this.message,
    required this.status,
    this.handledBy,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String seniorId;
  final String seniorName;
  final RequestType type;
  final String? message;
  final RequestStatus status;
  final LinkPerson?
  handledBy; // proche qui s'en occupe (hypothèse : {id, fullName})
  final DateTime createdAt; // UTC
  final DateTime updatedAt; // UTC

  bool get isOpen => status != RequestStatus.done;

  factory AssistanceRequest.fromJson(Map<String, dynamic> json) =>
      AssistanceRequest(
        id: json['id'] as String,
        seniorId: json['seniorId'] as String,
        seniorName: json['seniorName'] as String,
        type: RequestType.fromJson(json['type'] as String),
        message: json['message'] as String?,
        status: RequestStatus.fromJson(json['status'] as String),
        handledBy: json['handledBy'] == null
            ? null
            : LinkPerson.fromJson(json['handledBy'] as Map<String, dynamic>),
        createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
        updatedAt: DateTime.parse(json['updatedAt'] as String).toUtc(),
      );
}
