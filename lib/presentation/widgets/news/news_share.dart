import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/news.dart';
import '../../providers/news_engagement_provider.dart';

/// Opens the phone's share sheet with the public page of [news]. Entries meant
/// for one church or group have no public page, so they are not shared.
Future<void> shareNews(BuildContext context, News news, NewsEngagementProvider engagement) async {
  final url = news.publicUrl;
  if (url == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('Esta noticia es solo para su grupo y no tiene un enlace para compartir.'))),
    );
    return;
  }

  // iPad needs to know where the sheet comes from.
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  final result = await SharePlus.instance.share(
    ShareParams(text: '${news.title}\n$url', sharePositionOrigin: origin),
  );
  if (result.status != ShareResultStatus.dismissed) await engagement.countShare(news);
}
