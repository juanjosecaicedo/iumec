import 'news.dart';

class NewsPage {
  final List<News> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const NewsPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}
