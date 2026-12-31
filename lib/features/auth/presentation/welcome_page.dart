import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/session/session.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  static const legalNotice =
      'Aman Senior est un outil d’assistance et de coordination familiale. '
      'Il n’est pas un dispositif médical, un système de diagnostic ni un '
      'service de surveillance d’urgence garanti. Les rappels ne remplacent '
      'ni les prescriptions ni le suivi des professionnels de santé.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Aman Senior',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(legalNotice, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => context.go('/login'),
              child: const Text('Se connecter'),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 32),
              const Text('Mode développement :'),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () =>
                    ref.read(sessionProvider.notifier).signIn(UserRole.senior),
                child: const Text('Entrer comme senior (test)'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => ref
                    .read(sessionProvider.notifier)
                    .signIn(UserRole.caregiver),
                child: const Text('Entrer comme proche (test)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
