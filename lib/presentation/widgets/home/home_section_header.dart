import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// Title of a part of the home and, across from it, the way to all of it.
class HomeSectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onAction;
  final String? actionLabel;

  const HomeSectionHeader({super.key, required this.title, this.onAction, this.actionLabel});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: LuminaFaithDesignSystem.titleText(20, color: cs.onSurface)),
          ),
        ),
        if (onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: cs.onSurfaceVariant,
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.only(left: 12),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600),
            ),
            child: Text(actionLabel ?? context.tr('Ver todos')),
          ),
      ],
    );
  }
}
