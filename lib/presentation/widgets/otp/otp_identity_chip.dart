import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// Shows whose code is being verified, with a way to change it.
class OtpIdentityChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onChange;

  const OtpIdentityChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final style = theme.textTheme.bodySmall!.copyWith(
      color: cs.onSurface,
      fontWeight: FontWeight.w700,
      fontSize: 13,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Flexible(
            child: Text(label, style: style, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          TextButton(
            key: const ValueKey('otp_change_identity'),
            style: TextButton.styleFrom(
              backgroundColor: cs.surfaceContainer,
              shape: const StadiumBorder(),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              minimumSize: const Size(0, 30),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              textStyle: style.copyWith(fontSize: 12),
            ),
            onPressed: onChange,
            child: Text(context.tr('Cambiar')),
          ),
        ],
      ),
    );
  }
}
