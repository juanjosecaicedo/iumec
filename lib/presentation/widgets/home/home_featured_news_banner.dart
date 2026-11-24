import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/home_formatters.dart';

class HomeFeaturedNewsBanner extends StatelessWidget {
  final String? category;
  final DateTime? publishedAt;

  const HomeFeaturedNewsBanner({
    super.key,
    required this.category,
    required this.publishedAt,
  });

  @override
  Widget build(BuildContext context) {
    final dateText = publishedAt != null
        ? '${publishedAt!.day} ${shortMonthLabel(publishedAt!.month)} ${publishedAt!.year}'
        : context.tr('Publicado recientemente');

    final cs = Theme.of(context).colorScheme;
    return Container(
      height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              category ?? context.tr('Comunicado'),
              style: TextStyle(
                color: cs.onSurface,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            dateText,
            style: TextStyle(
              color: cs.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
