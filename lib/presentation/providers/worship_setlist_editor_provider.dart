import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_plan_assignment.dart';
import '../../domain/entities/worship_plan_detail.dart';
import '../../domain/entities/worship_setlist_item.dart';
import '../../domain/entities/worship_song_option.dart';
import '../../domain/usecases/save_worship_setlist_usecase.dart';
import '../../domain/usecases/search_worship_songs_usecase.dart';
import 'safe_notifier_mixin.dart';

/// One editing session of a plan's setlist: a draft that is only sent on save.
@injectable
class WorshipSetlistEditorProvider extends ChangeNotifier
    with SafeNotifierMixin {
  final SaveWorshipSetlistUseCase _save;
  final SearchWorshipSongsUseCase _search;
  WorshipSetlistEditorProvider(this._save, this._search);

  int _planId = 0;
  List<WorshipSetlistItem> _items = [];
  List<WorshipPlanAssignment> _people = [];
  bool _saving = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = {};

  List<WorshipSetlistItem> get items => _items;
  bool get saving => _saving;
  String? get error => _error;

  /// People who can sing: scheduled and not declined, once each.
  List<WorshipPlanAssignment> get leadChoices {
    final seen = <int>{};
    return _people.where((a) => !a.isDeclined && seen.add(a.memberId)).toList();
  }

  void start(WorshipPlanDetail plan) {
    _planId = plan.id;
    _items = [...plan.setlist];
    _people = plan.assignments;
    _error = null;
    _fieldErrors = {};
    notifyListeners();
  }

  String? errorFor(int index) {
    final prefix = 'items.$index.';
    final messages = [
      for (final e in _fieldErrors.entries)
        if (e.key.startsWith(prefix)) ...e.value,
    ];
    return messages.isEmpty ? null : messages.join(' ');
  }

  void reorder(int oldIndex, int newIndex) {
    _items.insert(newIndex, _items.removeAt(oldIndex));
    _fieldErrors = {};
    notifyListeners();
  }

  void remove(int index) {
    _items.removeAt(index);
    _fieldErrors = {};
    notifyListeners();
  }

  void addMoment(String title, {String? description, int? minutes}) =>
      saveMoment(null, title, description: description, minutes: minutes);

  /// Adds a moment, or with [index] replaces that one; [leadMemberId] is who
  /// takes it (must be one of [leadChoices]).
  void saveMoment(
    int? index,
    String title, {
    String? description,
    int? minutes,
    int? leadMemberId,
  }) {
    final notes = (description ?? '').trim();
    final lead = leadChoices.where((a) => a.memberId == leadMemberId);
    final moment =
        (index == null
                ? const WorshipSetlistItem(isSong: false, title: '')
                : _items[index])
            .withMoment(
              title: title.trim(),
              description: notes.isEmpty ? null : notes,
              minutes: minutes,
              leadMemberId: lead.isEmpty ? null : leadMemberId,
              leadName: lead.isEmpty ? null : lead.first.fullName,
            );
    index == null ? _items.add(moment) : _items[index] = moment;
    notifyListeners();
  }

  void addSong(WorshipSongOption song) {
    _items.add(
      WorshipSetlistItem(
        isSong: true,
        title: song.title,
        songId: song.id,
        artist: song.artist,
        key: song.defaultKey,
      ),
    );
    notifyListeners();
  }

  void setKey(int index, String key) {
    _items[index] = _items[index].withKey(key);
    notifyListeners();
  }

  void setLead(int index, WorshipPlanAssignment? person) {
    _items[index] = _items[index].withLead(person?.memberId, person?.fullName);
    notifyListeners();
  }

  /// Only the church's own songs, by title, artist or lyrics.
  Future<List<WorshipSongOption>> searchSongs(String query) => _search(query);

  /// Returns the saved plan, or null with [error] / field errors set.
  Future<WorshipPlanDetail?> save() async {
    if (_saving) return null;
    _saving = true;
    _error = null;
    _fieldErrors = {};
    notifyListeners();
    try {
      return await _save(_planId, _items);
    } on ValidationFailure catch (f) {
      _fieldErrors = f.fieldErrors;
      _error = f.message;
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'No se pudo guardar el setlist.';
    } finally {
      _saving = false;
      notifyListeners();
    }
    return null;
  }
}
