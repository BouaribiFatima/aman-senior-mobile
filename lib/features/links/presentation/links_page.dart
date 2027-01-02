import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/error_row.dart';
import '../../../core/widgets/initials_avatar.dart';
import '../domain/care_link.dart';
import 'links_providers.dart';

class LinksPage extends ConsumerWidget {
  const LinksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(linksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mes proches')),
      body: SafeArea(
        child: links.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => LoadError(
            message: e is AppException
                ? e.message
                : 'Impossible de charger vos proches.',
            onRetry: () => ref.invalidate(linksProvider),
          ),
          data: (list) => RefreshIndicator(
            onRefresh: () => ref.read(linksProvider.notifier).reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                FilledButton.icon(
                  onPressed: () => context.push('/senior/invite'),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Inviter un proche'),
                ),
                const SizedBox(height: 16),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'Vous n’avez pas encore de proche. Invitez quelqu’un pour qu’il puisse vous aider.',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final link in list) ...[
                  _LinkCard(link: link),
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

class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.link});
  final CareLink link;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final caregiver = link.caregiver;

    // Invitation envoyée, le proche n'a pas encore saisi le code.
    if (caregiver == null) {
      return Card(
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: const Icon(Icons.hourglass_top, size: 32),
          title: const Text('Invitation envoyée'),
          subtitle: const Text('En attente que votre proche saisisse le code.'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialsAvatar(name: caregiver.fullName),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        caregiver.fullName,
                        style: theme.textTheme.titleLarge,
                      ),
                      if (caregiver.phone != null)
                        Text(
                          caregiver.phone!,
                          style: theme.textTheme.bodyLarge,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (link.awaitsSeniorDecision) ...[
              Row(
                children: [
                  Icon(
                    Icons.notifications_active,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Souhaite devenir votre proche.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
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
            ] else ...[
              Text(link.visibleSummary, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.push('/senior/links/${link.id}'),
                child: const Text('Modifier les autorisations'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
