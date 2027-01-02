import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/session/session.dart';
import '../../../core/widgets/big_action_button.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../links/domain/care_link.dart';
import '../../links/presentation/links_providers.dart';

class SeniorHomePage extends ConsumerWidget {
  const SeniorHomePage({super.key});

  void _soon(BuildContext context) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('Bientôt disponible')));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firstName =
        ref.watch(sessionProvider)?.user.fullName.split(' ').first ?? '';
    final awaiting = (ref.watch(linksProvider).value ?? const <CareLink>[])
        .where((l) => l.awaitsSeniorDecision)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Bonjour $firstName'),
        actions: [
          TextButton(
            onPressed: () => ref.read(authControllerProvider).logout(),
            child: const Text('Quitter'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (awaiting.isNotEmpty) ...[
            _PendingBanner(link: awaiting.first, others: awaiting.length - 1),
            const SizedBox(height: 16),
          ],
          BigActionButton(
            icon: Icons.favorite,
            label: 'Je vais bien',
            onPressed: () => context.push('/senior/checkin'),
          ),
          const SizedBox(height: 16),
          BigActionButton(
            icon: Icons.medication,
            label: 'Mes médicaments',
            onPressed: () => context.push('/senior/medications'),
          ),
          const SizedBox(height: 16),
          BigActionButton(
            icon: Icons.event,
            label: 'Mes rendez-vous',
            onPressed: () => _soon(context),
          ),
          const SizedBox(height: 16),
          BigActionButton(
            icon: Icons.phone,
            label: 'Appeler ou demander de l’aide',
            onPressed: () => _soon(context),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => context.push('/senior/links'),
            icon: const Icon(Icons.people),
            label: const Text('Mes proches et autorisations'),
          ),
        ],
      ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.link, required this.others});
  final CareLink link;
  final int others;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = link.caregiver?.fullName ?? 'Un proche';
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.notifications_active,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$name souhaite devenir votre proche.'
                    '${others > 0 ? ' (et $others autre${others > 1 ? 's' : ''})' : ''}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.push('/senior/links/${link.id}'),
              child: const Text('Répondre'),
            ),
          ],
        ),
      ),
    );
  }
}
