import '../entities/news.dart';
import '../entities/news_page.dart';

abstract class NewsRepository {
  Future<NewsPage> getNewsPaged({
    int? memberId,
    String? documentNumber,
    int page = 1,
    int perPage = 15,
    String? category,
    String? search,
    String? sortBy,
    String? sortOrder,
    bool saved = false,
  });

  Future<News> getNewsDetail({
    required int id,
    int? memberId,
    String? documentNumber,
  });
}
