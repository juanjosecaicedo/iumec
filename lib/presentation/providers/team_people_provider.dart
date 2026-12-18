import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/channel_people.dart';
import '../../domain/entities/chat_people_target.dart';
import '../../domain/usecases/get_channel_people_usecase.dart';
import '../../domain/usecases/remove_team_member_usecase.dart';
import 'safe_notifier_mixin.dart';

/// The people of ONE team's or channel's chat: build one per screen.
@injectable
class TeamPeopleProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetChannelPeopleUseCase _getPeople;
  final RemoveTeamMemberUseCase _remove;
  TeamPeopleProvider(this._getPeople, this._remove);

  ChannelPeople? _people;
  String? _error;
  bool _removing = false;

  ChannelPeople? get people => _people;
  String? get error => _error;
  bool get removing => _removing;

  Future<void> load(int conversationId) async {
    _error = null;
    notifyListeners();
    try {
      _people = await _getPeople(conversationId);
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'No se pudo cargar el equipo.';
    }
    notifyListeners();
  }

  /// Returns what went wrong, or null once they are out of the team.
  Future<String?> remove(ChatPeopleTarget target, ChannelPerson person) async {
    if (_removing) return null;
    _removing = true;
    notifyListeners();
    try {
      await _remove(target, person.id);
      final p = _people;
      if (p != null) {
        _people = ChannelPeople(
          leaders: p.leaders,
          members: p.members.where((m) => m.id != person.id).toList(),
          readers: p.readers,
          canManage: p.canManage,
        );
      }
      return null;
    } on Failure catch (f) {
      return f.message;
    } catch (_) {
      return 'No se pudo quitar a esta persona.';
    } finally {
      _removing = false;
      notifyListeners();
    }
  }
}
