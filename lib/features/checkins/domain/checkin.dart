import '../../../core/clock.dart';

class Checkin {
  const Checkin({required this.date, required this.confirmedAt});

  final DateTime date; // le jour confirmé (sans heure)
  final DateTime confirmedAt; // instant en UTC

  factory Checkin.fromJson(Map<String, dynamic> json) {
    final d = DateTime.parse(json['checkinDate'] as String);
    return Checkin(
      date: DateTime(d.year, d.month, d.day),
      confirmedAt: DateTime.parse(json['confirmedAt'] as String).toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
    'checkinDate': dateKey(date),
    'confirmedAt': confirmedAt.toUtc().toIso8601String(),
  };
}

/// Réponse de POST /checkins : 201 la première fois, 200 si déjà confirmé.
class CheckinResult {
  const CheckinResult({required this.checkin, required this.alreadyConfirmed});
  final Checkin checkin;
  final bool alreadyConfirmed;
}
