import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';

enum NewsShareTarget { whatsapp, copy, more }

/// Null when closed without choosing.
Future<NewsShareTarget?> showNewsShareSheet(BuildContext context, News news) => showShareSheet(
  context,
  NewsShareSheet(
    heading: context.tr('Compartir noticia'),
    title: news.title,
    detail: context.tr('Enlace a la página pública'),
    copyLabel: context.tr('Copiar enlace'),
  ),
);

Future<NewsShareTarget?> showShareSheet(BuildContext context, NewsShareSheet sheet) =>
    showModalBottomSheet<NewsShareTarget>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 640),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(LuminaFaithDesignSystem.radiusXl)),
      ),
      builder: (_) => sheet,
    );

class NewsShareSheet extends StatelessWidget {
  final String heading;
  final String title;
  final String detail;
  final String copyLabel;

  const NewsShareSheet({
    super.key,
    required this.heading,
    required this.title,
    required this.detail,
    required this.copyLabel,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget option(String label, NewsShareTarget target) => InkWell(
      onTap: () => Navigator.pop(context, target),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 50),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant))),
        child: Text(label, style: LuminaFaithDesignSystem.interText(16)),
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(heading, style: LuminaFaithDesignSystem.titleText(18)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: LuminaFaithDesignSystem.interText(15, weight: FontWeight.w600)),
                  Text(
                    detail,
                    style: LuminaFaithDesignSystem.interText(13, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            option('WhatsApp', NewsShareTarget.whatsapp),
            option(copyLabel, NewsShareTarget.copy),
            option(context.tr('Más opciones'), NewsShareTarget.more),
          ],
        ),
      ),
    );
  }
}
