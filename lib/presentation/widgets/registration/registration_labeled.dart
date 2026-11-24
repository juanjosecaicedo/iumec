import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';

/// Field label placed above its input ("Correo electrónico", "(opcional)"),
/// plus an optional inline error for custom form fields.
class RegistrationLabeled extends StatelessWidget {
  final String label;
  final bool optional;
  final Widget child;
  final String? errorText;

  const RegistrationLabeled({
    super.key,
    required this.label,
    required this.child,
    this.optional = false,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
            children: [
              if (optional)
                TextSpan(
                  text: ' (${context.tr('opcional')})',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: cs.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        child,
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(errorText!, style: TextStyle(fontSize: 12, color: cs.error)),
        ],
      ],
    );
  }
}
