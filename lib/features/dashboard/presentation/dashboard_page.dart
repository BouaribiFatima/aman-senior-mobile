import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/clock.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/format.dart';
import '../../../core/widgets/error_row.dart';
import '../../appointments/domain/appointment.dart';
import '../../assistance/domain/assistance_request.dart';
import '../../medications/domain/intake.dart';
import '../../medications/presentation/intake_status_view.dart';
import '../domain/dashboard.dart';
import 'dashboard_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key, required this.seniorId});
  final String seniorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider(seniorId));
    return Scaffold(
      appBar: AppBar(
        title: Text(dashboard.value?.senior.fullName ?? 'Tableau de bord'),
      ),
      body: SafeArea(
        child: dashboard.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) {
            if (e is AppException && e.statusCode == 403) {
              return _NoAccess(message: e.message);
            }
            return LoadError(
              message: e is AppException
                  ? e.message
                  : 'Impossible de charger le tableau de bord.',
              onRetry: () => ref.invalidate(dashboardProvider(seniorId)),
            );
          },
          data: (d) => RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dashboardProvider(seniorId));
              await ref.read(dashboardProvider(seniorId).future);
            },
            child: _Content(dashboard: d),
          ),
        ),
      ),
    );
  }
}

class _NoAccess extends StatelessWidget {
  const _NoAccess({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, size: 72),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => context.pop(),
            child: const Text('Retour à mes seniors'),
          ),
        ],
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.dashboard});
  final Dashboard dashboard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = dashboard;
    final firstName = d.senior.fullName.split(' ').first;
    final now = ref.read(clockProvider)().toUtc();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (d.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              'Aucune information n’est partagée avec vous pour le moment. '
              '$firstName peut choisir ce que vous voyez depuis « Mes proches ».',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
        if (d.todayCheckin != null)
          _Section(
            icon: Icons.favorite,
            title: 'Aujourd’hui',
            child: _CheckinView(checkin: d.todayCheckin!, firstName: firstName),
          ),
        if (d.nextIntakes != null)
          _Section(
            icon: Icons.medication,
            title: 'Prises du jour',
            child: _IntakesView(intakes: d.nextIntakes!, now: now),
          ),
        if (d.nextAppointments != null)
          _Section(
            icon: Icons.event,
            title: 'Prochains rendez-vous',
            child: _AppointmentsView(appointments: d.nextAppointments!),
          ),
        if (d.openRequests != null)
          _Section(
            icon: Icons.volunteer_activism,
            title: 'Demandes d’aide ouvertes',
            child: _RequestsView(requests: d.openRequests!),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
  });
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleLarge),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckinView extends StatelessWidget {
  const _CheckinView({required this.checkin, required this.firstName});
  final TodayCheckin checkin;
  final String firstName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final confirmed = checkin.confirmed;
    final color = confirmed
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;
    return Row(
      children: [
        Icon(
          confirmed ? Icons.check_circle : Icons.hourglass_empty,
          color: color,
          size: 32,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            confirmed
                ? '$firstName a confirmé que tout va bien'
                      '${checkin.confirmedAt != null ? ' à ${formatTime(checkin.confirmedAt!)}' : ''}.'
                : 'Pas encore de confirmation aujourd’hui.',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _IntakesView extends StatelessWidget {
  const _IntakesView({required this.intakes, required this.now});
  final List<Intake> intakes;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (intakes.isEmpty) {
      return Text(
        'Aucune prise aujourd’hui.',
        style: theme.textTheme.bodyLarge,
      );
    }
    return Column(
      children: [
        for (final i in intakes) ...[
          Builder(
            builder: (context) {
              final v = intakeStatusView(
                i,
                theme.colorScheme,
                dueNow: !i.scheduledAt.isAfter(
                  now.add(const Duration(minutes: 30)),
                ),
              );
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 64,
                    child: Text(
                      formatTime(i.scheduledAt),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          i.medicationName,
                          style: theme.textTheme.titleMedium,
                        ),
                        Row(
                          children: [
                            Icon(v.icon, color: v.color, size: 20),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                v.text,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: v.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          if (i != intakes.last) const Divider(height: 20),
        ],
      ],
    );
  }
}

class _AppointmentsView extends StatelessWidget {
  const _AppointmentsView({required this.appointments});
  final List<Appointment> appointments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (appointments.isEmpty) {
      return Text(
        'Aucun rendez-vous à venir.',
        style: theme.textTheme.bodyLarge,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final a in appointments) ...[
          Text(a.title, style: theme.textTheme.titleMedium),
          Text(formatDateTime(a.startsAt), style: theme.textTheme.bodyLarge),
          if (a.doctorName != null)
            Text(a.doctorName!, style: theme.textTheme.bodyLarge),
          if (a.location != null)
            Text(a.location!, style: theme.textTheme.bodyLarge),
          if (a != appointments.last) const Divider(height: 20),
        ],
      ],
    );
  }
}

class _RequestsView extends StatelessWidget {
  const _RequestsView({required this.requests});
  final List<AssistanceRequest> requests;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (requests.isEmpty) {
      return Text('Aucune demande en cours.', style: theme.textTheme.bodyLarge);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final r in requests) ...[
          Text(r.type.label, style: theme.textTheme.titleMedium),
          if (r.message != null)
            Text(r.message!, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                r.status == RequestStatus.accepted
                    ? Icons.handshake
                    : Icons.mark_email_unread,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  r.handledBy != null
                      ? '${r.status.label} par ${r.handledBy!.fullName}'
                      : r.status.label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (r != requests.last) const Divider(height: 20),
        ],
      ],
    );
  }
}
