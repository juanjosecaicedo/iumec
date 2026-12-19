import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/prayer_wall_settings.dart';
import '../../domain/usecases/get_pray_queue_usecase.dart';
import '../../domain/usecases/get_prayer_wall_settings_usecase.dart';

/// Categories and rules of the church's wall, and how many requests wait for the member's prayer.
@lazySingleton
class PrayerWallProvider extends ChangeNotifier {
  final GetPrayerWallSettingsUseCase _getSettings;
  final GetPrayQueueUseCase _getQueue;

  PrayerWallProvider(this._getSettings, this._getQueue);

  PrayerWallSettings _settings = const PrayerWallSettings();
  int _waiting = 0;
  int _urgentWaiting = 0;
  bool _loaded = false;

  PrayerWallSettings get settings => _settings;
  int get waiting => _waiting;
  int get urgentWaiting => _urgentWaiting;
  bool get loaded => _loaded;

  Future<void> load(int memberId) async {
    await Future.wait([_loadSettings(memberId), refreshQueue(memberId)]);
    _loaded = true;
    notifyListeners();
  }

  Future<void> refreshQueue(int memberId) async {
    try {
      final queue = await _getQueue(memberId, limit: 1);
      _waiting = queue.total;
      _urgentWaiting = queue.urgent;
      notifyListeners();
    } catch (_) {
      // The banner is optional: the wall keeps working without it.
    }
  }

  Future<void> _loadSettings(int memberId) async {
    try {
      _settings = await _getSettings(memberId);
    } catch (_) {
      _settings = const PrayerWallSettings();
    }
  }
}
