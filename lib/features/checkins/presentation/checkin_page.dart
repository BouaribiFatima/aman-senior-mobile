import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/checkin.dart';
import 'checkin_providers.dart';

class CheckinPage extends ConsumerStatefulWidget {
  const CheckinPage({super.key});

  @override
  ConsumerState<CheckinPage> createState() => _CheckinPageState();
}

class _CheckinPageState extends ConsumerState<CheckinPage> {
  bool _busy = false;
  String? _error;
  String? _message;

  Future<void> _feedback() async {
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {
      // retour sonore ou tactile indisponible : sans importance
    }
  }

  Future<void> _confirm() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(checkinTodayProvider.notifier).confirm();
      unawaited(_feedback());
      if (mounted) {
        setState(
          () => _message = result.alreadyConfirmed
              ? 'C’est déjà noté.'
              : 'Merci ! C’est noté.',
        );
      }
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

  String _hhmm(DateTime instant) {
    final l = instant.toLocal();
    return '${l.hour.toString().padLeft(2, '0')}:'
        '${l.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(checkinTodayProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ma journée')),
      body: SafeArea(
        child: today.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => _LoadError(
            message: e is AppException
                ? e.message
                : 'Impossible de charger votre journée.',
            onRetry: () => ref.invalidate(checkinTodayProvider),
          ),
          data: (checkin) => checkin == null
              ? _buildAsk(context)
              : _buildDone(context, checkin),
        ),
      ),
    );
  }

  Widget _buildAsk(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Dites à vos proches que tout va bien aujourd’hui.',
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Semantics(
          button: true,
          label: 'Je vais bien',
          excludeSemantics: true,
          child: SizedBox(
            height: 160,
            child: FilledButton(
              onPressed: _busy ? null : _confirm,
              child: _busy
                  ? const SizedBox(
                      height: 40,
                      width: 40,
                      child: CircularProgressIndicator(strokeWidth: 5),
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite, size: 48),
                        SizedBox(height: 8),
                        Text(
                          'Je vais bien',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 24),
          _ErrorRow(message: _error!),
        ],
      ],
    );
  }

  Widget _buildDone(BuildContext context, Checkin checkin) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        Icon(Icons.check_circle, size: 120, color: theme.colorScheme.primary),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Text(
            _message ?? 'C’est déjà noté aujourd’hui.',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Confirmé à ${_hhmm(checkin.confirmedAt)}',
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Vos proches peuvent voir que tout va bien.',
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        OutlinedButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Retour à l’accueil'),
        ),
      ],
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
