import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../domain/entities/news.dart';
import '../../providers/news_engagement_provider.dart';
import 'news_share_sheet.dart';

/// Asks how to share the public page of [news] and does it. Entries meant for
/// one church or group have no public page, so they are not shared.
Future<void> shareNews(BuildContext context, News news, NewsEngagementProvider engagement) async {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) => messenger.showSnackBar(SnackBar(content: Text(text)));

  final url = news.publicUrl;
  if (url == null) {
    say(context.tr('Esta noticia es solo para su grupo y no tiene un enlace para compartir.'));
    return;
  }

  // iPad needs to know where the system's sheet comes from.
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  final copied = context.tr('Enlace copiado');
  final text = '${news.title}\n$url';

  switch (await showNewsShareSheet(context, news)) {
    case NewsShareTarget.whatsapp:
      await openExternalUrl('https://wa.me/?text=${Uri.encodeComponent(text)}');
    case NewsShareTarget.copy:
      await Clipboard.setData(ClipboardData(text: url));
      say(copied);
    case NewsShareTarget.more:
      final result = await SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin));
      if (result.status == ShareResultStatus.dismissed) return;
    case null:
      return;
  }
  await engagement.countShare(news);
}
