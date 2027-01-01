import 'package:material_ui/material_ui.dart';
import '../../../../../core/utils/chat_mentions.dart';
import '../../../../../domain/entities/chat_mention.dart';
import '../../../../providers/worship_conversation_provider.dart';
import '../../plan/plan_maybe_read.dart';
import '../format/chat_format_controller.dart';
import 'chat_mention_tile.dart';

/// Over the message box in a group: typing @ opens the list of its people,
/// narrowed by what follows, and picking one leaves «@Name » in the text,
/// as in WhatsApp. Nothing shows in a chat between two.
class ChatMentionPicker extends StatefulWidget {
  final ChatFormatController controller;
  final FocusNode focusNode;

  const ChatMentionPicker({super.key, required this.controller, required this.focusNode});

  @override
  State<ChatMentionPicker> createState() => _ChatMentionPickerState();
}

class _ChatMentionPickerState extends State<ChatMentionPicker> {
  List<ChatMention>? _people;
  bool _asked = false;

  /// Asks the chat for its people the first time an @ is typed.
  void _load() {
    if (_asked) return;
    _asked = true;
    maybeProvide<WorshipConversationProvider>(context)?.mentionable().then((people) {
      if (mounted) setState(() => _people = people);
    });
  }

  void _pick(({int start, String query}) found, ChatMention person) {
    final c = widget.controller;
    final next = insertChatMention(c.text, found.start, c.selection.baseOffset, person.name);
    c.mentions = [...c.mentions, person];
    c.value = TextEditingValue(text: next.text, selection: TextSelection.collapsed(offset: next.caret));
    widget.focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller, widget.focusNode]),
      builder: (context, _) {
        final c = widget.controller;
        final sel = c.selection;
        final found = widget.focusNode.hasFocus && sel.isValid && sel.isCollapsed
            ? chatMentionQuery(c.text, sel.baseOffset)
            : null;
        if (found != null) _load();
        final matches = found == null ? const <ChatMention>[] : matchChatMentions(_people ?? const [], found.query);
        return AnimatedSize(
          duration: const Duration(milliseconds: 150),
          alignment: Alignment.bottomCenter,
          child: matches.isEmpty || found == null
              ? const SizedBox(width: double.infinity)
              : _list(context, found, matches),
        );
      },
    );
  }

  Widget _list(BuildContext context, ({int start, String query}) found, List<ChatMention> matches) {
    final cs = Theme.of(context).colorScheme;
    // Part of the field: a tap on a person does not take the focus away.
    return TextFieldTapRegion(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 240),
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 4),
          children: [for (final person in matches) ChatMentionTile(person: person, onTap: () => _pick(found, person))],
        ),
      ),
    );
  }
}
