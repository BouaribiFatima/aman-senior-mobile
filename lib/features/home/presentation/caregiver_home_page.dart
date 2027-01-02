import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/error_row.dart';
import '../../../core/widgets/initials_avatar.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../links/domain/care_link.dart';
import '../../links/presentation/links_providers.dart';

class CaregiverHomePage extends ConsumerWidget {
  const CaregiverHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(linksProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes seniors'),
        actions: [
          TextButton(
            onPressed: () => ref.read(authControllerProvider).logout(),
            child: const Text('Quitter'),
          ),
        ],
      ),
      body: SafeArea(
        child: links.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => LoadError(
            message: e is AppException
                ? e.message
                : 'Impossible de charger vos seniors.',
            onRetry: () => ref.invalidate(linksProvider),
          ),
          data: (list) => RefreshIndicator(
            onRefresh: () => ref.read(linksProvider.notifier).reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                FilledButton.icon(
                  onPressed: () => context.push('/caregiver/add'),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Ajouter un senior (code)'),
                ),
                const SizedBox(height: 16),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'Vous ne suivez encore personne. Demandez un code à votre proche.',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final link in list) ...[
                  _SeniorCard(link: link),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SeniorCard extends StatelessWidget {
  const _SeniorCard({required this.link});
  final CareLink link;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = link.status == LinkStatus.active;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialsAvatar(name: link.senior.fullName),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    link.senior.fullName,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  active ? Icons.check_circle : Icons.hourglass_top,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    active ? 'Suivi actif' : 'En attente d’acceptation',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (active) ...[
              const SizedBox(height: 8),
              Text(link.visibleSummary, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tableau de bord : prochaine étape'),
                  ),
                ),
                child: const Text('Voir le tableau de bord'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
