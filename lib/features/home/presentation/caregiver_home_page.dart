import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/session/session.dart';

class CaregiverHomePage extends ConsumerWidget {
  const CaregiverHomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: const Text('Mes seniors'),
      actions: [
        TextButton(
          onPressed: () => ref.read(sessionProvider.notifier).signOut(),
          child: const Text('Quitter'),
        ),
      ],
    ),
    body: const Center(child: Text('Tableau de bord : étape 12')),
  );
}
