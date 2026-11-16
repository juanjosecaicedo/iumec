import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/member_birthday.dart';
import '../../domain/entities/spiritual_profile.dart';
import '../../domain/usecases/get_member_birthdays_usecase.dart';
import '../../domain/usecases/get_spiritual_profile_usecase.dart';

@lazySingleton
class MemberCommunityProvider extends ChangeNotifier {
  final GetSpiritualProfileUseCase _getProfile;
  final GetMemberBirthdaysUseCase _getBirthdays;

  MemberCommunityProvider(this._getProfile, this._getBirthdays);

  SpiritualProfile? _profile;
  List<MemberBirthday> _birthdays = [];
  bool _loading = false;
  String? _error;

  SpiritualProfile? get profile => _profile;
  List<MemberBirthday> get birthdays => _birthdays;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load(int memberId) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _getProfile(memberId: memberId),
        _getBirthdays(memberId: memberId),
      ]);
      _profile = results[0] as SpiritualProfile;
      _birthdays = results[1] as List<MemberBirthday>;
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar tu comunidad.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
