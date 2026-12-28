import 'package:material_ui/material_ui.dart';
import '../../../../../core/utils/chat_format.dart';

/// How each WhatsApp style looks, in messages and while typing.
TextStyle? chatSpanTextStyle(ChatSpanStyle style, Color ink) => switch (style) {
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
};
