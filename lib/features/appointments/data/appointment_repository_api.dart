import '../domain/appointment.dart';
import '../domain/appointment_repository.dart';

class AppointmentRepositoryApi implements AppointmentRepository {
  @override
  Future<List<Appointment>> getAppointments(String seniorId) =>
      throw UnimplementedError('Disponible à l’étape 10 (couche réseau).');
}
