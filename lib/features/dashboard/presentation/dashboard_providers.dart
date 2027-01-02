import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/clock.dart';
import '../../../core/config/app_config.dart';
import '../../../core/session/session.dart';
import '../../appointments/presentation/appointment_providers.dart';
import '../../assistance/presentation/assistance_providers.dart';
import '../../checkins/presentation/checkin_providers.dart';
import '../../links/presentation/links_providers.dart';
import '../../medications/presentation/intake_providers.dart';
import '../data/dashboard_repository_api.dart';
import '../data/dashboard_repository_mock.dart';
import '../domain/dashboard.dart';
import '../domain/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  if (!AppConfig.useMock) return DashboardRepositoryApi();
  return DashboardRepositoryMock(
    now: ref.read(clockProvider),
    currentUser: () => ref.read(sessionProvider)?.user,
    links: ref.read(linksRepositoryProvider),
    checkins: ref.read(checkinRepositoryProvider),
    intakes: ref.read(intakeRepositoryProvider),
    appointments: ref.read(appointmentRepositoryProvider),
    assistance: ref.read(assistanceRepositoryProvider),
  );
});

/// Rechargé à chaque ouverture de l'écran (autoDispose).
final dashboardProvider = FutureProvider.autoDispose.family<Dashboard, String>((
  ref,
  seniorId,
) {
  ref.watch(sessionProvider);
  return ref.read(dashboardRepositoryProvider).getDashboard(seniorId);
});
