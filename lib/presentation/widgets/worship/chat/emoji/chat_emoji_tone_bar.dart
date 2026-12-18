import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/emoji.dart';

const _toneNames = [
  'Tono amarillo',
  'Tono claro',
  'Tono claro medio',
  'Tono medio',
  'Tono oscuro medio',
  'Tono oscuro',
];

/// The six skin tones of [emoji]; the one in use is green. The choice is kept.
class ChatEmojiToneBar extends StatelessWidget {
  final Emoji emoji;
  final int selected;
  final ValueChanged<int> onPick;

  const ChatEmojiToneBar({
    super.key,
    required this.emoji,
    required this.selected,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (var t = 0; t < 6; t++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Semantics(
                        selected: t == selected,
                        label: context.tr(_toneNames[t]),
                        button: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => onPick(t),
                          child: Ink(
                            height: 46,
                            decoration: BoxDecoration(
                              color: t == selected
                                  ? cs.primaryContainer
                                  : cs.surfaceContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: ExcludeSemantics(
                                child: Text(
                                  emoji.withTone(t),
                                  style: const TextStyle(fontSize: 26),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(
                context.tr('Se recordará para la próxima vez.'),
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
