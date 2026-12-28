import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';
import '../../../domain/entities/news_live_event.dart';
import '../../providers/news_comments_provider.dart';
import 'news_comment_composer.dart';
import 'news_comments_list.dart';
import 'news_live_mixin.dart';
import 'news_totals.dart';

/// The comments of [news], live, with the box to write one at the bottom. It
/// fills the sheet of a phone or the right half of a large screen.
class NewsCommentsPanel extends StatelessWidget {
  final News news;

  /// Scrolls the list; the sheet brings its own.
  final ScrollController? scroll;
  final FocusNode? inputFocus;

  const NewsCommentsPanel({super.key, required this.news, this.scroll, this.inputFocus});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => sl<NewsCommentsProvider>()..open(news.id),
    child: _LiveComments(newsId: news.id, scroll: scroll, inputFocus: inputFocus),
  );
}

class _LiveComments extends StatefulWidget {
  final int newsId;
  final ScrollController? scroll;
  final FocusNode? inputFocus;

  const _LiveComments({required this.newsId, this.scroll, this.inputFocus});

  @override
  State<_LiveComments> createState() => _LiveCommentsState();
}

class _LiveCommentsState extends State<_LiveComments> with NewsLiveMixin {
  final _ownScroll = ScrollController();
  ScrollController get _scroll => widget.scroll ?? _ownScroll;

  @override
  void onNewsLive(NewsLiveEvent event) {
    final here = event.newsId == widget.newsId && event.change != NewsLiveChange.engagement;
    if (here || event.change == NewsLiveChange.connected) {
      settle(() => context.read<NewsCommentsProvider>().refreshLive());
    }
  }

  void _changed() => refreshNewsTotals(widget.newsId);

  /// New comments go on top; a reply stays where it was written.
  void _sent({required bool isReply}) {
    _changed();
    if (!isReply && _scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _ownScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Semantics(
          header: true,
          child: Text(
            context.tr('Comentarios'),
            textAlign: TextAlign.center,
            style: LuminaFaithDesignSystem.titleText(17, height: 1.4),
          ),
        ),
      ),
      Expanded(child: NewsCommentsList(controller: _scroll, onChanged: _changed)),
      NewsCommentComposer(focus: widget.inputFocus, onSent: _sent),
    ],
  );
}
