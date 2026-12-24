import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/chat_reaction.dart';
import '../../../../../domain/entities/worship_chat_message.dart';
import 'chat_reactions_list.dart';
import 'chat_emoji_style.dart';

/// Who reacted, one tab per emoji. The member's own row takes it back.
Future<void> openChatReactions(
  BuildContext context,
  WorshipChatMessage message, {
  required int memberId,
  required VoidCallback onRemoveMine,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (sheet) => _ChatReactionsSheet(message: message, memberId: memberId, onRemoveMine: onRemoveMine),
);

class _ChatReactionsSheet extends StatefulWidget {
  final WorshipChatMessage message;
  final int memberId;
  final VoidCallback onRemoveMine;

  const _ChatReactionsSheet({required this.message, required this.memberId, required this.onRemoveMine});

  @override
  State<_ChatReactionsSheet> createState() => _ChatReactionsSheetState();
}

class _ChatReactionsSheetState extends State<_ChatReactionsSheet> {
  String? _tab;

  @override
  Widget build(BuildContext context) {
    final all = widget.message.reactions;
    final groups = groupChatReactions(all);
    final total = all.length;
    final people = [
      for (final r in all)
        if (_tab == null || r.emoji == _tab) r,
    ]..sort((a, b) => (b.isBy(widget.memberId) ? 1 : 0) - (a.isBy(widget.memberId) ? 1 : 0));
    final title = context.tr(total == 1 ? '{count} reacción' : '{count} reacciones').replaceAll('{count}', '$total');
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                children: [
                  _chip(Text(context.tr('Todas {count}').replaceAll('{count}', '$total')), null),
                  for (final g in groups) _chip(Text.rich(TextSpan(children: [TextSpan(text: g.emoji, style: chatEmojiStyle(15)), TextSpan(text: ' ${g.count}')])), g.emoji),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ChatReactionsList(
                people: people,
                memberId: widget.memberId,
                onRemoveMine: () {
                  Navigator.of(context).pop();
                  widget.onRemoveMine();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(Widget label, String? tab) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: ChoiceChip(
      label: label,
      selected: _tab == tab,
      showCheckmark: false,
      onSelected: (_) => setState(() => _tab = tab),
    ),
  );
}
