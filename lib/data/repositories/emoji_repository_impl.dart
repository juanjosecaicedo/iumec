import 'package:injectable/injectable.dart';
import '../../domain/entities/emoji.dart';
import '../../domain/entities/emoji_preferences.dart';
import '../../domain/repositories/emoji_repository.dart';
import '../sources/local/emoji_local_data_source.dart';

@LazySingleton(as: EmojiRepository)
class EmojiRepositoryImpl implements EmojiRepository {
  final EmojiLocalDataSource _local;
  const EmojiRepositoryImpl(this._local);

  @override
  List<Emoji> getCatalog() => _local.catalog();

  @override
  Future<EmojiPreferences> getPreferences() => _local.read();

  @override
  Future<void> savePreferences(EmojiPreferences preferences) =>
      _local.save(preferences);
}
