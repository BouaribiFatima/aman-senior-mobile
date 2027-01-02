import '../../../core/clock.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/session/user_role.dart';
import '../../appointments/domain/appointment_repository.dart';
import '../../assistance/domain/assistance_repository.dart';
import '../../auth/domain/app_user.dart';
import '../../checkins/domain/checkin_repository.dart';
import '../../links/domain/care_link.dart';
import '../../links/domain/links_repository.dart';
import '../../medications/domain/intake_repository.dart';
import '../domain/dashboard.dart';
import '../domain/dashboard_repository.dart';

class DashboardRepositoryMock implements DashboardRepository {
  DashboardRepositoryMock({
    required this.now,
    required this.currentUser,
    required this.links,
    required this.checkins,
    required this.intakes,
    required this.appointments,
    required this.assistance,
    this.delay = const Duration(milliseconds: 450),
  });

  final Now now;
  final AppUser? Function() currentUser;
  final LinksRepository links;
  final CheckinRepository checkins;
  final IntakeRepository intakes;
  final AppointmentRepository appointments;
  final AssistanceRepository assistance;
  final Duration delay;

  @override
  Future<Dashboard> getDashboard(String seniorId) async {
    await Future.delayed(delay);
    final me = currentUser();
    if (me == null) {
      throw const AppException(
        'Session expirée. Reconnectez-vous.',
        statusCode: 401,
      );
    }
    const noAccess = AppException(
      'Vous n’avez pas accès à ces informations.',
      statusCode: 403,
    );
    if (me.role != UserRole.caregiver) throw noAccess;

    // Le mock des associations ne renvoie que celles de l'utilisateur connecté.
    final link = (await links.getLinks())
        .where((l) => l.senior.id == seniorId)
        .firstOrNull;
    if (link == null || link.status != LinkStatus.active) throw noAccess;

    // Une section n'est chargée que si le senior l'a autorisée (RG1, RG8).
    Future<T?> section<T>(
      PermissionScope scope,
      Future<T> Function() load,
    ) async => link.permissionFor(scope).canRead ? await load() : null;

    final today = dateOnly(now());
    final dayStart = DateTime(today.year, today.month, today.day);
    final dayEnd = DateTime(today.year, today.month, today.day + 1);

    final todayCheckin = await section(PermissionScope.checkins, () async {
      final list = await checkins.getCheckins(seniorId, today, today);
      return TodayCheckin(
        confirmed: list.isNotEmpty,
        confirmedAt: list.isEmpty ? null : list.first.confirmedAt,
      );
    });
    final nextIntakes = await section(
      PermissionScope.medications,
      () => intakes.getIntakes(seniorId, dayStart.toUtc(), dayEnd.toUtc()),
    );
    final nextAppointments = await section(
      PermissionScope.appointments,
      () => appointments.getAppointments(seniorId),
    );
    final openRequests = await section(PermissionScope.requests, () async {
      final all = await assistance.getRequests(seniorId);
      return all.where((r) => r.isOpen).toList();
    });

    return Dashboard(
      senior: link.senior,
      todayCheckin: todayCheckin,
      nextIntakes: nextIntakes,
      nextAppointments: nextAppointments,
      openRequests: openRequests,
    );
  }
}
