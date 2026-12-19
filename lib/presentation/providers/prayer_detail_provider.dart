import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/prayer_encouragement.dart';
import '../../domain/entities/prayer_request_update.dart';
import '../../domain/usecases/get_prayer_encouragements_usecase.dart';
import '../../domain/usecases/get_prayer_updates_usecase.dart';
import '../../domain/usecases/post_prayer_encouragement_usecase.dart';
import '../../domain/usecases/post_prayer_update_usecase.dart';

/// Updates and encouragements of the request open in the detail screen.
@injectable
class PrayerDetailProvider extends ChangeNotifier {
  final GetPrayerUpdatesUseCase _getUpdates;
  final GetPrayerEncouragementsUseCase _getEncouragements;
  final PostPrayerUpdateUseCase _postUpdate;
  final PostPrayerEncouragementUseCase _postEncouragement;

  PrayerDetailProvider(this._getUpdates, this._getEncouragements, this._postUpdate, this._postEncouragement);

  List<PrayerRequestUpdate> _updates = [];
  List<PrayerEncouragement> _encouragements = [];
  bool _loading = false;
  bool _posting = false;
  String? _error;

  List<PrayerRequestUpdate> get updates => _updates;
  List<PrayerEncouragement> get encouragements => _encouragements;
  bool get loading => _loading;
  bool get posting => _posting;
  String? get error => _error;

  Future<void> load(int id, int memberId) async {
    _loading = true;
    notifyListeners();
    try {
      final results = await Future.wait([_getUpdates(id, memberId), _getEncouragements(id, memberId)]);
      _updates = results[0] as List<PrayerRequestUpdate>;
      _encouragements = results[1] as List<PrayerEncouragement>;
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'No se pudo cargar la actividad.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Returns the new message, or null when it could not be sent ([error] says why).
  Future<PrayerEncouragement?> sendEncouragement(int id, int memberId, String body) =>
      _post(() async {
        final created = await _postEncouragement(id, memberId, body);
        _encouragements = [created, ..._encouragements];
        return created;
      });

  Future<PrayerRequestUpdate?> sendUpdate(int id, int memberId, String body) => _post(() async {
        final created = await _postUpdate(id, memberId, body);
        _updates = [created, ..._updates];
        return created;
      });

  Future<T?> _post<T>(Future<T> Function() action) async {
    if (_posting) return null;
    _posting = true;
    _error = null;
    notifyListeners();
    try {
      return await action();
    } on Failure catch (f) {
      _error = f.message;
      return null;
    } catch (_) {
      _error = 'No se pudo enviar.';
      return null;
    } finally {
      _posting = false;
      notifyListeners();
    }
  }
}
