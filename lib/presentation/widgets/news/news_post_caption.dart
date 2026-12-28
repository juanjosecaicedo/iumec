import 'package:material_ui/material_ui.dart';
import '../../../core/utils/home_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';

/// Title and first lines of a post. Without a picture the words are the post,
/// so they are larger.
class NewsPostCaption extends StatelessWidget {
  final News news;
  final bool large;

  const NewsPostCaption({super.key, required this.news, this.large = false});

  @override
  Widget build(BuildContext context) {
    final text = extractPlainText(news.content);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          news.title,
          maxLines: large ? null : 2,
          overflow: large ? null : TextOverflow.ellipsis,
          style: large
              ? LuminaFaithDesignSystem.titleText(22)
              : LuminaFaithDesignSystem.interText(15, weight: FontWeight.w600, height: 1.4),
        ),
        if (text.isNotEmpty) ...[
          SizedBox(height: large ? 8 : 2),
          Text(
            text,
            maxLines: large ? 8 : 2,
            overflow: TextOverflow.ellipsis,
            style: LuminaFaithDesignSystem.interText(large ? 16 : 15, height: large ? 1.5 : 1.4),
          ),
        ],
      ],
    );
  }
}
