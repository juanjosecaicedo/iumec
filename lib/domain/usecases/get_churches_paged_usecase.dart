import 'package:injectable/injectable.dart';
import '../entities/church_page.dart';
import '../repositories/church_repository.dart';

class GetChurchesPagedParams {
  final int page;
  final int perPage;
  final String? search;

  const GetChurchesPagedParams({
    this.page = 1,
    this.perPage = 15,
    this.search,
  });
}

@lazySingleton
class GetChurchesPagedUseCase {
  final ChurchRepository _repository;
  const GetChurchesPagedUseCase(this._repository);

  Future<ChurchPage> call(GetChurchesPagedParams params) =>
      _repository.getChurchesPaged(
        page: params.page,
        perPage: params.perPage,
        search: params.search,
      );
}
