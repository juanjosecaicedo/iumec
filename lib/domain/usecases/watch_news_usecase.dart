import 'package:injectable/injectable.dart';
import '../entities/news_live_event.dart';
import '../repositories/news_live_repository.dart';

@lazySingleton
class WatchNewsUseCase {
  final NewsLiveRepository _repository;
  const WatchNewsUseCase(this._repository);

  Stream<NewsLiveEvent> call() => _repository.watch();
}
