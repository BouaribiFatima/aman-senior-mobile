import '../../../core/clock.dart';
import '../domain/appointment.dart';
import '../domain/appointment_repository.dart';

class AppointmentRepositoryMock implements AppointmentRepository {
  AppointmentRepositoryMock({
    required this.now,
    this.delay = const Duration(milliseconds: 450),
  }) {
    final n = now().toUtc();
    // Guide, section 8 : 2 rendez-vous à venir.
    _bySenior['u-khadija'] = [
      Appointment(
        id: 'ap-1',
        title: 'Cardiologue',
        doctorName: 'Dr Bennani',
        location: 'Clinique Agdal, Rabat',
        startsAt: n.add(const Duration(days: 2, hours: 3)),
        remindMinutesBefore: 60,
        note: 'Apporter les analyses',
      ),
      Appointment(
        id: 'ap-2',
        title: 'Analyses de sang',
        location: 'Laboratoire du centre-ville',
        startsAt: n.add(const Duration(days: 9, hours: 1)),
        remindMinutesBefore: 120,
      ),
    ];
  }

  final Now now;
  final Duration delay;
  final Map<String, List<Appointment>> _bySenior = {};

  @override
  Future<List<Appointment>> getAppointments(String seniorId) async {
    await Future.delayed(delay);
    final t = now().toUtc();
    return (_bySenior[seniorId] ?? [])
        .where((a) => a.startsAt.isAfter(t))
        .toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }
}
