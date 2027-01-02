import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/format.dart';
import '../../../core/widgets/error_row.dart';
import '../domain/care_link.dart';
import 'links_providers.dart';

class InvitePage extends ConsumerStatefulWidget {
  const InvitePage({super.key});

  @override
  ConsumerState<InvitePage> createState() => _InvitePageState();
}

class _InvitePageState extends ConsumerState<InvitePage> {
  Invitation? _invitation;
  bool _busy = false;
  String? _error;

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final invitation = await ref.read(linksProvider.notifier).invite();
      if (mounted) setState(() => _invitation = invitation);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Une erreur est survenue. Réessayez.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final invitation = _invitation;
    return Scaffold(
      appBar: AppBar(title: const Text('Inviter un proche')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (invitation == null) ...[
              Text(
                'Créez un code et donnez-le à votre proche. Il le saisira dans son application.',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _create,
                child: _busy
                    ? const SizedBox(
                        height: 28,
                        width: 28,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : const Text('Créer un code'),
              ),
            ] else ...[
              Text(
                'Votre code',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Semantics(
                label: 'Code ${invitation.code.split('').join(' ')}',
                excludeSemantics: true,
                child: Text(
                  invitation.code,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 8,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Valable 24 heures, jusqu’à ${formatTime(invitation.expiresAt)}. Il ne sert qu’une fois.',
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Text(
                'Donnez ce code à votre proche. Vous recevrez sa demande, puis vous choisirez ce qu’il peut voir.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => context.pop(),
                child: const Text('Terminé'),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 24),
              ErrorRow(message: _error!),
            ],
          ],
        ),
      ),
    );
  }
}
