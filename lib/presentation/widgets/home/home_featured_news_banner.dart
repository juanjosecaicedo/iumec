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

    return Container(
      height: 100,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              category ?? context.tr('Comunicado'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            dateText,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
