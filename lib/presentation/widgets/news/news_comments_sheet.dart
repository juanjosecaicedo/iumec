import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';
import 'news_comments_panel.dart';

/// Opens the comments over the news, as a sheet that can be dragged.
Future<void> showNewsComments(BuildContext context, News news) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  clipBehavior: Clip.antiAlias,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(LuminaFaithDesignSystem.radiusXl)),
  ),
  builder: (_) => NewsCommentsSheet(news: news),
);

class NewsCommentsSheet extends StatefulWidget {
  final News news;
  const NewsCommentsSheet({super.key, required this.news});

  @override
  State<NewsCommentsSheet> createState() => _NewsCommentsSheetState();
}

class _NewsCommentsSheetState extends State<NewsCommentsSheet> {
  static const _initial = 0.74;
  static const _full = 1.0;
  final _size = DraggableScrollableController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_grow);
  }

  /// The keyboard takes half the screen: the comments get the rest.
  void _grow() {
    if (!_focus.hasFocus || !_size.isAttached) return;
    _size.animateTo(_full, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _focus.dispose();
    _size.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: DraggableScrollableSheet(
      controller: _size,
      expand: false,
      initialChildSize: _initial,
      minChildSize: 0.4,
      maxChildSize: _full,
      snap: true,
      snapSizes: const [_initial],
      // Its own messenger, or the errors would show behind the sheet.
      builder: (context, scroll) => ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: false,
          body: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(child: NewsCommentsPanel(news: widget.news, scroll: scroll, inputFocus: _focus)),
            ],
          ),
        ),
      ),
    ),
  );
}
