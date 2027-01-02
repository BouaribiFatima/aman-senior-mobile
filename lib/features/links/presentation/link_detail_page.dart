import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_row.dart';
import '../../../core/widgets/initials_avatar.dart';
import '../domain/care_link.dart';
import 'links_providers.dart';

enum _Level { none, read, write }

class LinkDetailPage extends ConsumerStatefulWidget {
  const LinkDetailPage({super.key, required this.linkId});
  final String linkId;

  @override
  ConsumerState<LinkDetailPage> createState() => _LinkDetailPageState();
}

class _LinkDetailPageState extends ConsumerState<LinkDetailPage> {
  Map<PermissionScope, _Level>? _levels;
  bool _busy = false;
  String? _error;

  _Level _levelOf(Permission p) =>
      p.canWrite ? _Level.write : (p.canRead ? _Level.read : _Level.none);

  List<Permission> _toPermissions() => [
    for (final s in PermissionScope.values)
      Permission(
        scope: s,
        canRead: _levels![s] != _Level.none,
        canWrite: _levels![s] == _Level.write,
      ),
  ];

  Future<void> _run(Future<void> Function() action, String doneMessage) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(doneMessage)));
      context.pop();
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
    final links = ref.watch(linksProvider);
    final notifier = ref.read(linksProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Autorisations')),
      body: SafeArea(
        child: links.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => LoadError(
            message: 'Impossible de charger cette association.',
            onRetry: () => ref.invalidate(linksProvider),
          ),
          data: (list) {
            final matches = list.where((l) => l.id == widget.linkId);
            if (matches.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Cette demande n’est plus disponible.',
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => context.pop(),
                      child: const Text('Retour'),
                    ),
                  ],
                ),
              );
            }
            final link = matches.first;
            final name = link.caregiver?.fullName ?? 'Ce proche';
            final isRequest = link.status == LinkStatus.pending;
            _levels ??= {
              for (final s in PermissionScope.values)
                s: _levelOf(link.permissionFor(s)),
            };

            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Row(
                  children: [
                    InitialsAvatar(name: name),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(name, style: theme.textTheme.titleLarge),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  isRequest
                      ? '$name souhaite devenir votre proche. Choisissez ce qu’il pourra voir ou modifier.'
                      : 'Choisissez ce que $name peut voir ou modifier.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                for (final scope in PermissionScope.values) ...[
                  Text(scope.label, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (level, label) in const [
                        (_Level.none, 'Aucun accès'),
                        (_Level.read, 'Voir'),
                        (_Level.write, 'Voir et modifier'),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          labelStyle: theme.textTheme.bodyLarge,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          selected: _levels![scope] == level,
                          onSelected: _busy
                              ? null
                              : (_) => setState(() => _levels![scope] = level),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                if (_error != null) ...[
                  ErrorRow(message: _error!),
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () => _run(
                          () => isRequest
                              ? notifier.accept(link.id, _toPermissions())
                              : notifier.updatePermissions(
                                  link.id,
                                  _toPermissions(),
                                ),
                          isRequest
                              ? '$name fait maintenant partie de vos proches.'
                              : 'Autorisations enregistrées.',
                        ),
                  child: Text(isRequest ? 'Accepter $name' : 'Enregistrer'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () async {
                          final ok = await confirmDialog(
                            context,
                            title: isRequest
                                ? 'Refuser $name ?'
                                : 'Retirer $name ?',
                            message: isRequest
                                ? '$name ne verra aucune de vos informations.'
                                : '$name ne verra plus aucune de vos informations.',
                            confirmLabel: isRequest ? 'Refuser' : 'Retirer',
                          );
                          if (ok) {
                            await _run(
                              () => notifier.revoke(link.id),
                              isRequest
                                  ? 'Demande refusée.'
                                  : '$name a été retiré.',
                            );
                          }
                        },
                  child: Text(isRequest ? 'Refuser' : 'Retirer ce proche'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
