import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/clock.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/feedback.dart';
import '../../../core/format.dart';
import '../domain/intake.dart';
import 'intake_providers.dart';

class MedicationsTodayPage extends ConsumerStatefulWidget {
  const MedicationsTodayPage({super.key});

  @override
  ConsumerState<MedicationsTodayPage> createState() =>
      _MedicationsTodayPageState();
}

class _MedicationsTodayPageState extends ConsumerState<MedicationsTodayPage> {
  Timer? _timer;
  String? _busyId;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Remet la liste à jour chaque minute (une prise peut devenir « manquée »).
    _timer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => ref.invalidate(todayIntakesProvider),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _run(Intake intake, {required bool confirm}) async {
    setState(() {
      _busyId = intake.id;
      _error = null;
    });
    try {
      final notifier = ref.read(todayIntakesProvider.notifier);
      if (confirm) {
        await notifier.confirm(intake.id);
      } else {
        await notifier.postpone(intake.id);
      }
      unawaited(successFeedback());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              confirm
                  ? 'C’est noté : ${intake.medicationName}.'
                  : 'Reporté de ${Intake.postponeMinutes} minutes.',
            ),
          ),
        );
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
      ref.invalidate(
        todayIntakesProvider,
      ); // se remettre à jour avec le serveur
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Une erreur est survenue. Réessayez.');
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final intakes = ref.watch(todayIntakesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mes médicaments')),
      body: SafeArea(
        child: intakes.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => _LoadError(
            message: e is AppException
                ? e.message
                : 'Impossible de charger vos médicaments.',
            onRetry: () => ref.invalidate(todayIntakesProvider),
          ),
          data: (list) => _buildList(context, list),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<Intake> list) {
    final theme = Theme.of(context);
    final now = ref.read(clockProvider)().toUtc();
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(todayIntakesProvider);
        await ref.read(todayIntakesProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Aujourd’hui', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          if (_error != null) ...[
            _ErrorRow(message: _error!),
            const SizedBox(height: 12),
          ],
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  Icon(
                    Icons.medication_outlined,
                    size: 72,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Aucune prise prévue aujourd’hui.',
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          for (final intake in list) ...[
            _IntakeCard(
              intake: intake,
              dueNow: !intake.scheduledAt.isAfter(
                now.add(const Duration(minutes: 30)),
              ),
              busy: _busyId == intake.id,
              anyBusy: _busyId != null,
              onConfirm: () => _run(intake, confirm: true),
              onPostpone: () => _run(intake, confirm: false),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Text(
            'Aman Senior ne remplace ni votre ordonnance ni l’avis de votre médecin.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _IntakeCard extends StatelessWidget {
  const _IntakeCard({
    required this.intake,
    required this.dueNow,
    required this.busy,
    required this.anyBusy,
    required this.onConfirm,
    required this.onPostpone,
  });

  final Intake intake;
  final bool dueNow; // l'heure est (presque) arrivée : on propose les boutons
  final bool busy;
  final bool anyBusy;
  final VoidCallback onConfirm;
  final VoidCallback onPostpone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final actionable = intake.isOpen && dueNow;

    final (icon, text, color) = switch (intake.status) {
      IntakeStatus.taken => (
        Icons.check_circle,
        'Pris à ${formatTime(intake.confirmedAt ?? intake.scheduledAt)}',
        scheme.primary,
      ),
      IntakeStatus.missed => (
        Icons.cancel,
        'Manquée : cette prise est terminée',
        scheme.error,
      ),
      IntakeStatus.postponed => (
        Icons.schedule,
        'Reportée (${intake.postponedCount} sur ${Intake.maxPostpones})',
        scheme.onSurface,
      ),
      IntakeStatus.pending =>
        dueNow
            ? (
                Icons.notifications_active,
                'À prendre maintenant',
                scheme.primary,
              )
            : (
                Icons.schedule,
                'À prendre à ${formatTime(intake.scheduledAt)}',
                scheme.onSurface,
              ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatTime(intake.scheduledAt),
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        intake.medicationName,
                        style: theme.textTheme.titleLarge,
                      ),
                      if (intake.dosageNote != null)
                        Text(
                          intake.dosageNote!,
                          style: theme.textTheme.bodyLarge,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (actionable) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: anyBusy ? null : onConfirm,
                child: busy
                    ? const SizedBox(
                        height: 28,
                        width: 28,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : const Text('Pris'),
              ),
              const SizedBox(height: 8),
              if (intake.canPostpone)
                OutlinedButton(
                  onPressed: anyBusy ? null : onPostpone,
                  child: Text('Reporter de ${Intake.postponeMinutes} minutes'),
                )
              else
                Text(
                  'Vous avez déjà reporté ${Intake.maxPostpones} fois.',
                  style: theme.textTheme.bodyLarge,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(color: scheme.error)),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ErrorRow(message: message),
          const SizedBox(height: 24),
          FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    );
  }
}
