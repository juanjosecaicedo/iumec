import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../../core/utils/chat_format.dart';
import '../../../../../core/utils/chat_mentions.dart';
import '../../../../../domain/entities/chat_mention.dart';
import 'chat_span_style.dart';

/// A message's text with WhatsApp formatting: bold, italic, lists, quotes…
/// and each «@Name» of someone mentioned in green; a member's opens their profile.
class ChatFormattedText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final List<ChatMention> mentions;
  final ValueChanged<int>? onOpenMember;

  const ChatFormattedText(this.text, {super.key, required this.style, this.mentions = const [], this.onOpenMember});

  @override
  State<ChatFormattedText> createState() => _ChatFormattedTextState();
}

class _ChatFormattedTextState extends State<ChatFormattedText> {
  final _taps = <TapGestureRecognizer>[];

  @override
  void dispose() {
    _drop();
    super.dispose();
  }

  void _drop() {
    for (final tap in _taps) {
      tap.dispose();
    }
    _taps.clear();
  }

  Iterable<InlineSpan> _spans(ChatSpan s, Color ink, Color accent) sync* {
    final look = chatSpanTextStyle(s.style, ink);
    for (final piece in splitChatMentions(s.text, widget.mentions)) {
      final who = piece.mention;
      if (who == null) {
        yield TextSpan(text: piece.text, style: look);
        continue;
      }
      final open = widget.onOpenMember;
      final tap = open != null && who.type == 'member' ? (TapGestureRecognizer()..onTap = () => open(who.id)) : null;
      if (tap != null) _taps.add(tap);
      yield TextSpan(
        text: piece.text,
        style: (look ?? const TextStyle()).copyWith(color: accent, fontWeight: FontWeight.w600),
        recognizer: tap,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    _drop();
    final cs = Theme.of(context).colorScheme;
    final ink = widget.style.color ?? cs.onSurface;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in parseChatLines(widget.text))
          _line(line, Text.rich(TextSpan(style: widget.style, children: [for (final s in line.spans) ..._spans(s, ink, cs.primary)])), ink),
      ],
    );
  }

  Widget _line(ChatLine line, Widget rich, Color ink) => switch (line.kind) {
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
          child: Text(line.marker!, textAlign: TextAlign.end, style: widget.style.copyWith(color: ink.withValues(alpha: 0.7))),
        ),
        const SizedBox(width: 8),
        Flexible(child: rich),
      ],
    ),
    ChatLineKind.text => rich,
  };
}
