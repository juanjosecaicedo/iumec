import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/utils/chat_format.dart';
import '../../../../../domain/entities/chat_poll.dart';
import '../worship_chat_scope.dart';

/// The pinned messages at the top of the chat: tap to go to the message;
/// with several, the next tap goes to the next one.
class ChatPinnedBar extends StatefulWidget {
  final List<ChatPin> pinned;

  const ChatPinnedBar({super.key, required this.pinned});

  static const height = 56.0;

  @override
  State<ChatPinnedBar> createState() => _ChatPinnedBarState();
}

class _ChatPinnedBarState extends State<ChatPinnedBar> {
  int _index = 0;

  String _preview(ChatPin pin) => pin.type == 'poll' ? '📊 ${pin.body}' : chatPlainText(pin.body);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pins = widget.pinned;
    final at = _index % pins.length;
    final pin = pins[at];
    final position = context.tr('{n} de {total}').replaceAll('{n}', '${at + 1}').replaceAll('{total}', '${pins.length}');
    final title = '${context.tr('Mensaje fijado')}${pins.length > 1 ? ' $position' : ''}';
    return Material(
      color: cs.surface,
      child: InkWell(
        onTap: () {
          WorshipChatScope.maybeOf(context)?.onJumpTo?.call(pin.id);
          setState(() => _index = (at + 1) % pins.length);
        },
        child: Container(
          height: ChatPinnedBar.height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outlineVariant))),
          child: Semantics(
            button: true,
            label: '$title: ${_preview(pin)}',
            excludeSemantics: true,
            child: Row(children: [
              Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < pins.length; i++)
                  Container(
                    width: 3,
                    height: pins.length > 1 ? 12 : 28,
                    margin: const EdgeInsets.symmetric(vertical: 1),
                    decoration: BoxDecoration(
                      color: i == at ? cs.primary : cs.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ]),
              const SizedBox(width: 10),
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.primary)),
                  Text(_preview(pin), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
              Icon(Icons.push_pin_outlined, size: 18, color: cs.onSurfaceVariant),
            ]),
          ),
        ),
      ),
    );
  }
}
