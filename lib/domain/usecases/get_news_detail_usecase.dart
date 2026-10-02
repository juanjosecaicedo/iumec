import 'package:injectable/injectable.dart';
import '../entities/news.dart';
import '../repositories/news_repository.dart';

class GetNewsDetailParams {
  final int id;
  final int? memberId;
  final String? documentNumber;

  const GetNewsDetailParams({
    required this.id,
    this.memberId,
    this.documentNumber,
  });
}

@lazySingleton
class GetNewsDetailUseCase {
  final NewsRepository _repository;

  const GetNewsDetailUseCase(this._repository);

  Future<News> call(GetNewsDetailParams params) {
    return _repository.getNewsDetail(
      id: params.id,
      memberId: params.memberId,
      documentNumber: params.documentNumber,
    );
  }
}
