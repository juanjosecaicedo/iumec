import 'package:material_ui/material_ui.dart';
import '../../../../../core/utils/chat_format.dart';
import 'chat_span_style.dart';

/// The message box's text, shown as it will be sent: the formatted words
/// with their style and the markers in gray, as WhatsApp does while typing.
class ChatFormatController extends TextEditingController {
  ChatFormatController({super.text});

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final cs = Theme.of(context).colorScheme;
    final ink = style?.color ?? cs.onSurface;
    final faint = TextStyle(color: cs.onSurfaceVariant.withValues(alpha: 0.7));
    final composing = withComposing && value.isComposingRangeValid ? value.composing : TextRange.empty;
    final children = <InlineSpan>[];
    var last = 0;
    void plain(int to) {
      if (to > last) children.add(TextSpan(text: text.substring(last, to)));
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
