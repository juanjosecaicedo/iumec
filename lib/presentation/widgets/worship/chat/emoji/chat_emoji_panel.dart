import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/emoji.dart';
import '../../../../providers/emoji_picker_provider.dart';
import 'chat_emoji_footer.dart';
import 'chat_emoji_grid.dart';
import 'chat_emoji_groups.dart';
import 'chat_emoji_search_field.dart';
import 'chat_emoji_tabs.dart';
import 'chat_emoji_tone_bar.dart';

/// The emoji picker: search, category tabs, the emojis and a delete key.
/// [onEmoji] gets the character to write where the cursor is.
class ChatEmojiPanel extends StatefulWidget {
  final EmojiPickerProvider picker;
  final ValueChanged<String> onEmoji;
  final VoidCallback onBackspace;

  const ChatEmojiPanel({
    super.key,
    required this.picker,
    required this.onEmoji,
    required this.onBackspace,
  });

  @override
  State<ChatEmojiPanel> createState() => _ChatEmojiPanelState();
}

class _ChatEmojiPanelState extends State<ChatEmojiPanel> {
  Emoji? _toning;

  EmojiPickerProvider get _p => widget.picker;

  void _write(String char) {
    setState(() => _toning = null);
    widget.onEmoji(char);
  }

  String _title(BuildContext context) => _p.searching
      ? context.tr('Resultados')
      : context.tr(chatEmojiTabLabel(_p.group));

  String _empty(BuildContext context) => _p.searching
      ? context.tr('Ningún emoji coincide con «{query}».')
          .replaceAll('{query}', _p.query.trim())
      : context.tr('Aquí aparecerán los emojis que más uses.');

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _p,
      builder: (context, _) => Column(
        children: [
          ChatEmojiSearchField(onChanged: (q) {
            setState(() => _toning = null);
            _p.setQuery(q);
          }),
          if (!_p.searching)
            ChatEmojiTabs(
              selected: _p.group,
              onSelect: (g) {
                setState(() => _toning = null);
                _p.showGroup(g);
              },
            ),
          Expanded(
            child: Stack(
              children: [
                ChatEmojiGrid(
                  key: ValueKey('${_p.group}|${_p.searching}'),
                  title: _title(context),
                  choices: _p.choices,
                  empty: _empty(context),
                  onPick: (c) => _write(_p.pick(c)),
                  onTones: (e) => setState(() => _toning = e),
                ),
                if (_toning != null)
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 8,
                    child: ChatEmojiToneBar(
                      emoji: _toning!,
                      selected: _p.toneOf(_toning!),
                      onPick: (t) => _write(_p.pickTone(_toning!, t)),
                    ),
                  ),
              ],
            ),
          ),
          ChatEmojiFooter(onBackspace: widget.onBackspace),
        ],
      ),
    );
  }
}
