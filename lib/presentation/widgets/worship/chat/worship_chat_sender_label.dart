import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Sender's name with its short tag ("Programa") as a small green pill.
class WorshipChatSender extends StatelessWidget {
  final String name;
  final String? label;
  const WorshipChatSender({super.key, required this.name, this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ),
          if (label != null)
            Container(
              margin: const EdgeInsets.only(left: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                label == 'Dirección' && AppStrings.of(context).isEnglish
                    ? context.tr('Dirección del ministerio')
                    : context.tr(label!),
                style: TextStyle(
                  fontSize: 10,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
