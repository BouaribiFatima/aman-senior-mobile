import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/error_row.dart';
import 'links_providers.dart';

class EnterCodePage extends ConsumerStatefulWidget {
  const EnterCodePage({super.key});

  @override
  ConsumerState<EnterCodePage> createState() => _EnterCodePageState();
}

class _EnterCodePageState extends ConsumerState<EnterCodePage> {
  final _controller = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _controller.text.trim();
    if (code.length != 6) {
      setState(() => _error = 'Le code comporte 6 chiffres.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(linksProvider.notifier).acceptCode(code);
      if (mounted) setState(() => _sent = true);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un senior')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: _sent ? _sentView(theme) : _formView(theme),
        ),
      ),
    );
  }

  List<Widget> _sentView(ThemeData theme) => [
    const SizedBox(height: 16),
    Icon(Icons.hourglass_top, size: 96, color: theme.colorScheme.primary),
    const SizedBox(height: 16),
    Text(
      'Demande envoyée',
      style: theme.textTheme.headlineSmall,
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 12),
    Text(
      'Dès que la personne aura accepté, elle apparaîtra dans votre liste avec ses informations.',
      style: theme.textTheme.bodyLarge,
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 32),
    FilledButton(
      onPressed: () => context.pop(),
      child: const Text('Retour à mes seniors'),
    ),
  ];

  List<Widget> _formView(ThemeData theme) => [
    Text(
      'Saisissez le code à 6 chiffres que votre proche vous a donné.',
      style: theme.textTheme.titleMedium,
    ),
    const SizedBox(height: 24),
    TextFormField(
      controller: _controller,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      style: const TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: 8,
      ),
      decoration: const InputDecoration(labelText: 'Code'),
      onFieldSubmitted: (_) => _submit(),
    ),
    if (_error != null) ...[
      const SizedBox(height: 16),
      ErrorRow(message: _error!),
    ],
    const SizedBox(height: 24),
    FilledButton(
      onPressed: _busy ? null : _submit,
      child: _busy
          ? const SizedBox(
              height: 28,
              width: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            )
          : const Text('Valider'),
    ),
  ];
}
