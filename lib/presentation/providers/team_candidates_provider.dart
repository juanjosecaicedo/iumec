import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/channel_people.dart';
import '../../domain/entities/chat_people_target.dart';
import '../../domain/usecases/add_team_members_usecase.dart';
import '../../domain/usecases/get_team_candidates_usecase.dart';
import 'safe_notifier_mixin.dart';

/// Search and selection of people for ONE team or channel: build one per
/// screen.
@injectable
class TeamCandidatesProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetTeamCandidatesUseCase _getCandidates;
  final AddTeamMembersUseCase _add;
  TeamCandidatesProvider(this._getCandidates, this._add);

  /// What the API takes in one go.
  static const maxSelected = 50;

  ChatPeopleTarget _target = const ChatPeopleTarget.direct();
  String _search = '';
  int _page = 1;
  int _request = 0;
  bool _hasMore = false;
  bool _loading = false;
  bool _saving = false;
  String? _error;
  List<ChannelPerson> _items = [];
  final Map<int, ChannelPerson> _selected = {};

  List<ChannelPerson> get items => _items;
  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;
  int get selectedCount => _selected.length;
  bool isSelected(ChannelPerson p) => _selected.containsKey(p.id);

  Future<void> search(ChatPeopleTarget target, [String text = '']) {
    _target = target;
    _search = text.trim();
    return _fetch(1);
  }

  Future<void> loadMore() async {
    if (_loading || !_hasMore) return;
    await _fetch(_page + 1);
  }

  Future<void> _fetch(int page) async {
    final request = ++_request;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _getCandidates(
        _target,
        search: _search,
        page: page,
      );
      if (request != _request) return; // a newer search took over
      _items = page == 1 ? result.items : [..._items, ...result.items];
      _page = page;
      _hasMore = result.hasMore;
    } on Failure catch (f) {
      if (request == _request) _error = f.message;
    } catch (_) {
      if (request == _request) _error = 'No se pudieron cargar las personas.';
    } finally {
      if (request == _request) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void toggle(ChannelPerson person) {
    if (person.inTeam || _saving) return;
    if (_selected.remove(person.id) == null &&
        _selected.length < maxSelected) {
      _selected[person.id] = person;
    }
    notifyListeners();
  }

  /// The people added, or null if it failed (see [error]). For a channel
  /// still to be created, only the people chosen.
  Future<List<ChannelPerson>?> save() async {
    if (_saving || _selected.isEmpty) return null;
    if (_target.kind == ChatPeopleKind.newChannel) {
      return _selected.values.toList();
    }
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      return await _add(_target, _selected.keys.toList());
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'No se pudieron agregar las personas.';
    } finally {
      _saving = false;
      notifyListeners();
    }
    return null;
  }
}
