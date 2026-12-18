import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/emoji.dart';
import '../../../../providers/emoji_picker_provider.dart';
import 'chat_emoji_cell.dart';

/// The emojis of the open tab or of the search, under their section title.
class ChatEmojiGrid extends StatelessWidget {
  final String title;
  final List<EmojiChoice> choices;
  final String empty;
  final ValueChanged<EmojiChoice> onPick;
  final ValueChanged<Emoji> onTones;

  const ChatEmojiGrid({
    super.key,
    required this.title,
    required this.choices,
    required this.empty,
    required this.onPick,
    required this.onTones,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final english = AppStrings.of(context).isEnglish;
    final muted = TextStyle(fontSize: 13, color: cs.onSurfaceVariant);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          sliver: SliverToBoxAdapter(
            child: Text(title, style: muted.copyWith(fontWeight: FontWeight.w600)),
          ),
        ),
        if (choices.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverToBoxAdapter(
              child: Text(empty, textAlign: TextAlign.center, style: muted),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 50,
                mainAxisExtent: 46,
              ),
              itemCount: choices.length,
              itemBuilder: (context, i) {
                final c = choices[i];
                return ChatEmojiCell(
                  char: c.char,
                  name: english ? c.emoji.nameEn : c.emoji.name,
                  hasTones: c.emoji.hasTones,
                  onTap: () => onPick(c),
                  onTones: () => onTones(c.emoji),
                );
              },
            ),
          ),
      ],
    );
  }
}
