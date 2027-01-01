import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/session/session.dart';
import '../../../core/widgets/big_action_button.dart';
import '../../auth/presentation/auth_controller.dart';
import 'package:go_router/go_router.dart';

class SeniorHomePage extends ConsumerWidget {
  const SeniorHomePage({super.key});

  void _soon(BuildContext context) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('Bientôt disponible')));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
        ],
      ),
    );
  }
}
