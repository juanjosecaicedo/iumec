import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// One step of the contact change: a text, a field and the main button.
class MemberContactChangeStep extends StatelessWidget {
  final String title;
  final String message;
  final TextEditingController controller;
  final String fieldLabel;
  final TextInputType keyboardType;
  final bool isCode;
  final String actionLabel;
  final VoidCallback? onAction;
  final String? error;
  final Widget? footer;

  const MemberContactChangeStep({
    super.key,
    required this.title,
    required this.message,
    required this.controller,
    required this.fieldLabel,
    required this.keyboardType,
    required this.actionLabel,
    required this.onAction,
    this.isCode = false,
    this.error,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(message, style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
        const SizedBox(height: 16),
        TextField(
          key: ValueKey(isCode ? 'contact_change_code' : 'contact_change_value'),
          controller: controller,
          autofocus: true,
          keyboardType: keyboardType,
          maxLength: isCode ? 6 : null,
          inputFormatters:
              isCode ? [FilteringTextInputFormatter.digitsOnly] : null,
          onSubmitted: (_) => onAction?.call(),
          decoration: InputDecoration(labelText: fieldLabel, counterText: ''),
        ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Text(error!, style: text.bodySmall?.copyWith(color: cs.error)),
        ],
        const SizedBox(height: 16),
        FilledButton(
          key: const ValueKey('contact_change_action'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: onAction,
          child: Text(actionLabel),
        ),
        ?footer,
      ],
    );
  }
}
