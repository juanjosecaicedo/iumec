import 'package:injectable/injectable.dart';
import '../../domain/entities/news.dart';
import '../../domain/entities/news_page.dart';
import '../../domain/repositories/news_repository.dart';
import '../sources/remote/news_remote_data_source.dart';

@LazySingleton(as: NewsRepository)
class NewsRepositoryImpl implements NewsRepository {
  final NewsRemoteDataSource _remote;

  const NewsRepositoryImpl(this._remote);

  @override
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
  }) {
    return _remote.getNewsPaged(
      memberId: memberId,
      documentNumber: documentNumber,
      page: page,
      perPage: perPage,
      category: category,
      search: search,
      sortBy: sortBy,
      sortOrder: sortOrder,
      saved: saved,
    );
  }

  @override
  Future<News> getNewsDetail({
    required int id,
    int? memberId,
    String? documentNumber,
  }) {
    return _remote.getNewsDetail(
      id: id,
      memberId: memberId,
      documentNumber: documentNumber,
    );
  }
}
