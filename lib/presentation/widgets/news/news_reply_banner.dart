import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// "Respondiendo a Marta" above the text field, with a way out.
class NewsReplyBanner extends StatelessWidget {
  final String name;
  final VoidCallback onCancel;

  const NewsReplyBanner({super.key, required this.name, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Expanded(
          child: Text(
            context.tr('Respondiendo a {name}').replaceAll('{name}', name),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LuminaFaithDesignSystem.interText(14, color: muted),
          ),
        ),
        TextButton(
          onPressed: onCancel,
          style: TextButton.styleFrom(
            foregroundColor: muted,
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            textStyle: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600),
          ),
          child: Text(context.tr('Cancelar')),
        ),
      ],
    );
  }
}
