import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/clock.dart';
import '../../../core/config/app_config.dart';
import '../data/appointment_repository_api.dart';
import '../data/appointment_repository_mock.dart';
import '../domain/appointment_repository.dart';

final appointmentRepositoryProvider = Provider<AppointmentRepository>((ref) {
  return AppConfig.useMock
      ? AppointmentRepositoryMock(now: ref.read(clockProvider))
      : AppointmentRepositoryApi();
});
