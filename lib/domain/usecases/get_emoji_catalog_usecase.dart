import 'package:injectable/injectable.dart';
import '../entities/emoji.dart';
import '../repositories/emoji_repository.dart';

@lazySingleton
class GetEmojiCatalogUseCase {
  final EmojiRepository _repository;
  const GetEmojiCatalogUseCase(this._repository);

  List<Emoji> call() => _repository.getCatalog();
}
