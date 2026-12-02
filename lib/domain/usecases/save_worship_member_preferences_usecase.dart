import 'package:injectable/injectable.dart';
import '../entities/worship_member_preferences.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class SaveWorshipMemberPreferencesUseCase {
  final WorshipSongsRepository _repository;
  const SaveWorshipMemberPreferencesUseCase(this._repository);

  Future<void> call(WorshipMemberPreferences prefs) =>
      _repository.saveMemberPreferences(prefs);
}
