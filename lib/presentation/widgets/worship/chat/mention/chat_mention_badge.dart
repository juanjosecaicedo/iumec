import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// The @ beside the unread count while a message that mentions the member is
/// unread, as in WhatsApp.
class ChatMentionBadge extends StatelessWidget {
  const ChatMentionBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      label: context.tr('Te mencionaron'),
      excludeSemantics: true,
      child: Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
        child: Text('@', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.onPrimary, height: 1)),
      ),
    );
  }
}
