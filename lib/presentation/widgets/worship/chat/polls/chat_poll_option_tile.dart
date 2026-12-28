import 'package:material_ui/material_ui.dart';
import '../../../../../core/utils/color_utils.dart';
import '../../../../../domain/entities/chat_poll.dart';
import '../../common/worship_avatar.dart';

/// One option: its mark, the text, the faces of who voted and their share.
class ChatPollOptionTile extends StatelessWidget {
  final ChatPollOption option;
  final bool mine;
  final bool multiple;
  final int voters;
  final Color ink;

  /// The color of your own vote, readable on the bubble.
  final Color accent;
  final VoidCallback onTap;

  const ChatPollOptionTile({
    super.key,
    required this.option,
    required this.mine,
    required this.multiple,
    required this.voters,
    required this.ink,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final count = option.votes.length;
    final share = voters == 0 ? 0.0 : count / voters;
    final mark = mine ? accent : ink.withValues(alpha: 0.55);
    return Semantics(
      checked: mine,
      inMutuallyExclusiveGroup: !multiple,
      label: '${option.text}, $count',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: mine ? cs.primaryContainer : Colors.transparent,
                    border: Border.all(color: mark, width: 2),
                    borderRadius: BorderRadius.circular(multiple ? 5 : 10),
                  ),
                  child: mine ? Icon(Icons.check, size: 13, color: cs.primary) : null,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(option.text, style: TextStyle(color: ink, fontSize: 15))),
                for (final v in option.votes.reversed.take(3))
                  Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: WorshipAvatar(v.name, size: 20, avatarUrl: v.avatarUrl,
                        color: v.color == null ? null : parseHexColor(v.color!)),
                  ),
                const SizedBox(width: 8),
                Text('$count', style: TextStyle(color: ink, fontWeight: FontWeight.w600)),
              ]),
              Padding(
                padding: const EdgeInsets.only(left: 30, top: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: share,
                    minHeight: 6,
                    color: mine ? accent : ink.withValues(alpha: 0.55),
                    backgroundColor: ink.withValues(alpha: 0.12),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
