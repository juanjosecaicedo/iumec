import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/daily_verse_formatters.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../domain/entities/daily_verse.dart';
import '../news/news_share_sheet.dart';

/// Shares the words of [verse]; its video is shared from the story. Calls
/// [onShared] once it is, and before leaving for WhatsApp: in the background
/// the app may not get to count it, and WhatsApp never says if it was sent.
Future<void> shareDailyVerse(BuildContext context, DailyVerse verse, {required VoidCallback onShared}) async {
  final messenger = ScaffoldMessenger.of(context);
  final copied = context.tr('Texto copiado');
  final text = '${quotedVerse(verse.verseText)}\n\n${verse.displayReference}';

  // iPad needs to know where the system's sheet comes from.
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;

  final target = await showShareSheet(
    context,
    NewsShareSheet(
      heading: context.tr('Compartir versículo'),
      title: verse.displayReference,
      detail: context.tr('Versículo del día'),
      copyLabel: context.tr('Copiar texto'),
    ),
  );
  switch (target) {
    case NewsShareTarget.whatsapp:
      onShared();
      await openExternalUrl('https://wa.me/?text=${Uri.encodeComponent(text)}');
    case NewsShareTarget.copy:
      await Clipboard.setData(ClipboardData(text: text));
      onShared();
      messenger.showSnackBar(SnackBar(content: Text(copied)));
    case NewsShareTarget.more:
      final result = await SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin));
      if (result.status != ShareResultStatus.dismissed) onShared();
    case null:
      return;
  }
}
