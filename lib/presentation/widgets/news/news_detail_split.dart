import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';
import 'news_comments_panel.dart';
import 'news_detail_post.dart';

/// The post on the left and its comments on the right, in one frame.
class NewsDetailSplit extends StatefulWidget {
  final News news;
  final Future<void> Function() onRefresh;

  const NewsDetailSplit({super.key, required this.news, required this.onRefresh});

  @override
  State<NewsDetailSplit> createState() => _NewsDetailSplitState();
}

class _NewsDetailSplitState extends State<NewsDetailSplit> {
  final _input = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040 + 48),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Material(
            color: cs.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: cs.outlineVariant),
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: widget.onRefresh,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      child: NewsDetailPost(news: widget.news, onComment: _input.requestFocus),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: NewsCommentsPanel(news: widget.news, inputFocus: _input)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
