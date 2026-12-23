import 'package:injectable/injectable.dart';
import '../entities/news_page.dart';
import '../repositories/news_repository.dart';

class GetNewsPagedParams {
  final int? memberId;
  final String? documentNumber;
  final int page;
  final int perPage;
  final String? category;
  final String? search;
  final String? sortBy;
  final String? sortOrder;
  final bool saved;

  const GetNewsPagedParams({
    this.memberId,
    this.documentNumber,
    this.page = 1,
    this.perPage = 15,
    this.category,
    this.search,
    this.sortBy,
    this.sortOrder,
    this.saved = false,
  });
}

@lazySingleton
class GetNewsPagedUseCase {
  final NewsRepository _repository;

  const GetNewsPagedUseCase(this._repository);

  Future<NewsPage> call(GetNewsPagedParams params) {
    return _repository.getNewsPaged(
      memberId: params.memberId,
      documentNumber: params.documentNumber,
      page: params.page,
      perPage: params.perPage,
      category: params.category,
      search: params.search,
      sortBy: params.sortBy,
      sortOrder: params.sortOrder,
      saved: params.saved,
    );
  }
}
