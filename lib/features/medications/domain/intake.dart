enum IntakeStatus {
  pending('PENDING'),
  taken('TAKEN'),
  postponed('POSTPONED'),
  missed('MISSED');

  const IntakeStatus(this.json);
  final String json;

  static IntakeStatus fromJson(String value) => IntakeStatus.values.firstWhere(
    (s) => s.json == value,
    orElse: () => throw FormatException('Statut de prise inconnu : $value'),
  );
}

class Intake {
  const Intake({
    required this.id,
    required this.medicationName,
    this.dosageNote,
    required this.scheduledAt,
    required this.status,
    this.postponedCount = 0,
    this.confirmedAt,
  });

  static const int maxPostpones = 2;
  static const int postponeMinutes = 15;
  static const int missedAfterMinutes = 60;

  final String id;
  final String medicationName;
  final String? dosageNote;
  final DateTime scheduledAt; // UTC
  final IntakeStatus status;
  final int postponedCount;
  final DateTime? confirmedAt; // UTC

  /// La prise peut encore être confirmée ou reportée.
  bool get isOpen =>
      status == IntakeStatus.pending || status == IntakeStatus.postponed;
  bool get canPostpone => isOpen && postponedCount < maxPostpones;

  Intake copyWith({
    DateTime? scheduledAt,
    IntakeStatus? status,
    int? postponedCount,
    DateTime? confirmedAt,
  }) => Intake(
    id: id,
    medicationName: medicationName,
    dosageNote: dosageNote,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    status: status ?? this.status,
    postponedCount: postponedCount ?? this.postponedCount,
    confirmedAt: confirmedAt ?? this.confirmedAt,
  );

  factory Intake.fromJson(Map<String, dynamic> json) => Intake(
    id: json['id'] as String,
    medicationName: json['medicationName'] as String,
    dosageNote: json['dosageNote'] as String?,
    scheduledAt: DateTime.parse(json['scheduledAt'] as String).toUtc(),
    status: IntakeStatus.fromJson(json['status'] as String),
    postponedCount: (json['postponedCount'] as num?)?.toInt() ?? 0,
    confirmedAt: json['confirmedAt'] == null
        ? null
        : DateTime.parse(json['confirmedAt'] as String).toUtc(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'medicationName': medicationName,
    'dosageNote': dosageNote,
    'scheduledAt': scheduledAt.toUtc().toIso8601String(),
    'status': status.json,
    'postponedCount': postponedCount,
    'confirmedAt': confirmedAt?.toUtc().toIso8601String(),
  };
}
