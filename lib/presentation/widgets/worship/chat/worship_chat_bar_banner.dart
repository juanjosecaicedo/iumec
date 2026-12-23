import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// What the next message does, over the field: answer a message or edit one.
/// [title] and [cancelTooltip] are translation keys; [text] is the message's.
class WorshipChatBarBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final String cancelTooltip;
  final VoidCallback onCancel;

  const WorshipChatBarBanner({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.cancelTooltip,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: cs.primary,
                    ),
                  ),
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: context.tr(cancelTooltip),
            onPressed: onCancel,
            style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
            icon: Icon(Icons.close, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
