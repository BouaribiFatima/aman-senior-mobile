import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/session/session.dart';
import '../../auth/presentation/auth_controller.dart';

class CaregiverHomePage extends ConsumerWidget {
  const CaregiverHomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: Text(
        'Bonjour ${ref.watch(sessionProvider)?.user.fullName.split(' ').first ?? ''}',
      ),
      actions: [
        TextButton(
          onPressed: () => ref.read(authControllerProvider).logout(),
          child: const Text('Quitter'),
        ),
      ],
    ),
    body: const Center(child: Text('Tableau de bord : étape 12')),
  );
}
