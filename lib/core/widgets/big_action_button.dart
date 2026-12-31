import 'package:flutter/material.dart';

class BigActionButton extends StatelessWidget {
  const BigActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
      color: Theme.of(context).colorScheme.onPrimary,
    );
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: double.infinity,
        height: 96,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 34),
          label: Text(label, maxLines: 2, style: textStyle),
        ),
      ),
    );
  }
}
