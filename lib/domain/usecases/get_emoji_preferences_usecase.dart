import 'package:injectable/injectable.dart';
import '../entities/emoji_preferences.dart';
import '../repositories/emoji_repository.dart';

@lazySingleton
class GetEmojiPreferencesUseCase {
  final EmojiRepository _repository;
  const GetEmojiPreferencesUseCase(this._repository);

  Future<EmojiPreferences> call() => _repository.getPreferences();
}
