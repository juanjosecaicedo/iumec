import 'package:material_ui/material_ui.dart';
import '../../../../../core/utils/chat_format.dart';

/// A message's text with WhatsApp formatting: bold, italic, lists, quotes…
class ChatFormattedText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const ChatFormattedText(this.text, {super.key, required this.style});

  TextSpan _span(ChatSpan s, Color ink) => TextSpan(
    text: s.text,
    style: switch (s.style) {
      ChatSpanStyle.plain => null,
      ChatSpanStyle.bold => const TextStyle(fontWeight: FontWeight.w700),
      ChatSpanStyle.italic => const TextStyle(fontStyle: FontStyle.italic),
      ChatSpanStyle.strike => const TextStyle(decoration: TextDecoration.lineThrough),
      ChatSpanStyle.mono => const TextStyle(fontFamily: 'monospace', fontFamilyFallback: ['Courier']),
      ChatSpanStyle.code => TextStyle(
        fontFamily: 'monospace',
        fontFamilyFallback: const ['Courier'],
        backgroundColor: ink.withValues(alpha: 0.1),
      ),
    },
  );

  @override
  Widget build(BuildContext context) {
    final ink = style.color ?? Theme.of(context).colorScheme.onSurface;
    final lines = parseChatLines(text);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          _line(line, ink),
      ],
    );
  }

  Widget _line(ChatLine line, Color ink) {
    final rich = Text.rich(TextSpan(style: style, children: [for (final s in line.spans) _span(s, ink)]));
    return switch (line.kind) {
      ChatLineKind.quote => Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.only(left: 10),
        decoration: BoxDecoration(border: Border(left: BorderSide(color: ink.withValues(alpha: 0.5), width: 3))),
        child: Opacity(opacity: 0.85, child: rich),
      ),
      ChatLineKind.bullet || ChatLineKind.number => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Text(line.marker!, textAlign: TextAlign.end, style: style.copyWith(color: ink.withValues(alpha: 0.7))),
          ),
          const SizedBox(width: 8),
          Flexible(child: rich),
        ],
      ),
      ChatLineKind.text => rich,
    };
  }
}
