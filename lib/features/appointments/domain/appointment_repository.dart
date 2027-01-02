import 'appointment.dart';

abstract class AppointmentRepository {
  /// GET /seniors/{id}/appointments : les rendez-vous à venir, triés par date.
  Future<List<Appointment>> getAppointments(String seniorId);
}
