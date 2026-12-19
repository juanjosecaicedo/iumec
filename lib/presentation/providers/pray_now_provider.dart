import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/usecases/get_pray_queue_usecase.dart';
import '../../domain/usecases/toggle_pray_usecase.dart';

/// One "pray now" session: goes through the queue one request at a time.
@injectable
class PrayNowProvider extends ChangeNotifier {
  final GetPrayQueueUseCase _getQueue;
  final TogglePrayUseCase _togglePray;

  PrayNowProvider(this._getQueue, this._togglePray);

  List<PrayerRequest> _queue = [];
  final List<PrayerRequest> _skipped = [];
  int _index = 0;
  int _prayed = 0;
  int _urgentPrayed = 0;
  bool _loading = false;
  bool _sending = false;
  String? _error;

  List<PrayerRequest> get queue => _queue;
  int get index => _index;
  int get prayed => _prayed;
  int get urgentPrayed => _urgentPrayed;
  int get skipped => _skipped.length;
  bool get loading => _loading;
  bool get sending => _sending;
  String? get error => _error;
  bool get finished => !_loading && _index >= _queue.length;
  PrayerRequest? get current => _index < _queue.length ? _queue[_index] : null;

  Future<void> start(int memberId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _getQueue(memberId);
      _queue = result.items;
      _index = 0;
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'No se pudieron cargar las peticiones.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> prayCurrent(int memberId) async {
    final request = current;
    if (request == null || _sending) return;
    _sending = true;
    notifyListeners();
    try {
      await _togglePray(id: request.id, memberId: memberId);
      _prayed++;
      if (request.isUrgent) _urgentPrayed++;
    } catch (_) {
      _error = 'No se pudo registrar tu oración.';
    } finally {
      _sending = false;
      _index++;
      notifyListeners();
    }
  }

  void skipCurrent() {
    final request = current;
    if (request == null) return;
    _skipped.add(request);
    _index++;
    notifyListeners();
  }

  /// Starts again with the requests skipped in this session.
  void restartWithSkipped() {
    _queue = List.of(_skipped);
    _skipped.clear();
    _index = 0;
    notifyListeners();
  }
}
