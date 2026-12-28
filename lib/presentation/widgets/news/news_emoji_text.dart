import 'package:material_ui/material_ui.dart';
import '../worship/chat/reactions/chat_emoji_style.dart';

/// "❤", alone or joined to more emojis (❤️‍🔥). The text font has its own black
/// one, so it needs the emoji font.
final _heart = RegExp('\u2764\uFE0F?(?:\u200D[\u{1F000}-\u{1FAFF}\u2640\u2642]\uFE0F?)*', unicode: true);

/// [text] with its hearts in color.
List<InlineSpan> emojiSpans(String text, {double size = 15}) {
  final spans = <InlineSpan>[];
  var at = 0;
  for (final match in _heart.allMatches(text)) {
    if (match.start > at) spans.add(TextSpan(text: text.substring(at, match.start)));
    spans.add(TextSpan(text: match[0], style: chatEmojiStyle(size)));
    at = match.end;
  }
  if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
  return spans;
}

/// A text field that shows them in color too while writing.
class EmojiTextController extends TextEditingController {
  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    if (!_heart.hasMatch(text) || (withComposing && value.isComposingRangeValid)) {
      return super.buildTextSpan(context: context, style: style, withComposing: withComposing);
    }
    return TextSpan(style: style, children: emojiSpans(text, size: style?.fontSize ?? 16));
  }
}
