import 'package:injectable/injectable.dart';
import '../entities/emoji_preferences.dart';
import '../repositories/emoji_repository.dart';

@lazySingleton
class SaveEmojiPreferencesUseCase {
  final EmojiRepository _repository;
  const SaveEmojiPreferencesUseCase(this._repository);

  Future<void> call(EmojiPreferences preferences) =>
      _repository.savePreferences(preferences);
}
