import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';

enum NewsShareTarget { whatsapp, copy, more }

/// Null when closed without choosing.
Future<NewsShareTarget?> showNewsShareSheet(BuildContext context, News news) =>
    showModalBottomSheet<NewsShareTarget>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 640),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(LuminaFaithDesignSystem.radiusXl)),
      ),
      builder: (_) => NewsShareSheet(title: news.title),
    );

class NewsShareSheet extends StatelessWidget {
  final String title;
  const NewsShareSheet({super.key, required this.title});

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
            Text(context.tr('Compartir noticia'), style: LuminaFaithDesignSystem.titleText(18)),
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
                    context.tr('Enlace a la página pública'),
                    style: LuminaFaithDesignSystem.interText(13, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            option('WhatsApp', NewsShareTarget.whatsapp),
            option(context.tr('Copiar enlace'), NewsShareTarget.copy),
            option(context.tr('Más opciones'), NewsShareTarget.more),
          ],
        ),
      ),
    );
  }
}
