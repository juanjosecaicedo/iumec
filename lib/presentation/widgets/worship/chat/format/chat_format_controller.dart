import 'package:material_ui/material_ui.dart';
import '../../../../../core/utils/chat_format.dart';
import '../../../../../core/utils/chat_mentions.dart';
import '../../../../../domain/entities/chat_mention.dart';
import 'chat_span_style.dart';

/// The message box's text, shown as it will be sent: the formatted words
/// with their style and the markers in gray, and the people mentioned with
/// @ in green, as WhatsApp does while typing.
class ChatFormatController extends TextEditingController {
  ChatFormatController({super.text});

  /// The people picked from the @ list for this text.
  List<ChatMention> mentions = [];

  /// The mentions still in the text, once, emptying the list for the next one.
  List<ChatMention> takeMentions() {
    final kept = keptChatMentions(text, mentions);
    mentions = [];
    return kept;
  }

  @override
  void clear() {
    mentions = [];
    super.clear();
  }

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final cs = Theme.of(context).colorScheme;
    final ink = style?.color ?? cs.onSurface;
    final faint = TextStyle(color: cs.onSurfaceVariant.withValues(alpha: 0.7));
    final composing = withComposing && value.isComposingRangeValid ? value.composing : TextRange.empty;
    final children = <InlineSpan>[];
    var last = 0;
    final tagged = TextStyle(color: cs.primary, fontWeight: FontWeight.w600);
    void plain(int to) {
      if (to <= last) return;
      for (final piece in splitChatMentions(text.substring(last, to), mentions)) {
        children.add(TextSpan(text: piece.text, style: piece.mention == null ? null : tagged));
      }
    }

    for (final f in chatFormatMatches(text)) {
      // While the keyboard is still composing a word inside, leave it plain.
      if (composing.isValid && composing.start < f.end && composing.end > f.start) continue;
      plain(f.start);
      final look = chatSpanTextStyle(f.style, ink);
      children
        ..add(TextSpan(text: text.substring(f.start, f.start + f.mark), style: faint))
        ..add(TextSpan(text: text.substring(f.start + f.mark, f.end - f.mark), style: look))
        ..add(TextSpan(text: text.substring(f.end - f.mark, f.end), style: faint));
      last = f.end;
    }
    plain(text.length);
    if (children.isEmpty) return super.buildTextSpan(context: context, style: style, withComposing: withComposing);
    return TextSpan(style: style, children: children);
  }
}
