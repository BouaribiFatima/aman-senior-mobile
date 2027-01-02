import '../../appointments/domain/appointment.dart';
import '../../assistance/domain/assistance_request.dart';
import '../../links/domain/care_link.dart';
import '../../medications/domain/intake.dart';

class TodayCheckin {
  const TodayCheckin({required this.confirmed, this.confirmedAt});
  final bool confirmed;
  final DateTime? confirmedAt; // UTC

  factory TodayCheckin.fromJson(Map<String, dynamic> json) => TodayCheckin(
    confirmed: json['confirmed'] as bool,
    confirmedAt: json['confirmedAt'] == null
        ? null
        : DateTime.parse(json['confirmedAt'] as String).toUtc(),
  );
}

class Dashboard {
  const Dashboard({
    required this.senior,
    this.todayCheckin,
    this.nextIntakes,
    this.nextAppointments,
    this.openRequests,
  });

  final LinkPerson senior;
  final TodayCheckin? todayCheckin; // portée CHECKINS
  final List<Intake>? nextIntakes; // portée MEDICATIONS
  final List<Appointment>? nextAppointments; // portée APPOINTMENTS
  final List<AssistanceRequest>? openRequests; // portée REQUESTS

  /// Aucune section partagée.
  bool get isEmpty =>
      todayCheckin == null &&
      nextIntakes == null &&
      nextAppointments == null &&
      openRequests == null;

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    List<T>? list<T>(String key, T Function(Map<String, dynamic>) parse) {
      final raw = json[key] as List?;
      return raw?.map((e) => parse(e as Map<String, dynamic>)).toList();
    }

    return Dashboard(
      senior: LinkPerson.fromJson(json['senior'] as Map<String, dynamic>),
      todayCheckin: json['todayCheckin'] == null
          ? null
          : TodayCheckin.fromJson(json['todayCheckin'] as Map<String, dynamic>),
      nextIntakes: list('nextIntakes', Intake.fromJson),
      nextAppointments: list('nextAppointments', Appointment.fromJson),
      openRequests: list('openRequests', AssistanceRequest.fromJson),
    );
  }
}
