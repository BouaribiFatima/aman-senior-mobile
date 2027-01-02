class Appointment {
  const Appointment({
    required this.id,
    required this.title,
    this.doctorName,
    this.location,
    required this.startsAt,
    required this.remindMinutesBefore,
    this.note,
  });

  final String id;
  final String title;
  final String? doctorName;
  final String? location;
  final DateTime startsAt; // UTC
  final int remindMinutesBefore;
  final String? note;

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
    id: json['id'] as String,
    title: json['title'] as String,
    doctorName: json['doctorName'] as String?,
    location: json['location'] as String?,
    startsAt: DateTime.parse(json['startsAt'] as String).toUtc(),
    remindMinutesBefore: (json['remindMinutesBefore'] as num).toInt(),
    note: json['note'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'doctorName': doctorName,
    'location': location,
    'startsAt': startsAt.toUtc().toIso8601String(),
    'remindMinutesBefore': remindMinutesBefore,
    'note': note,
  };
}
