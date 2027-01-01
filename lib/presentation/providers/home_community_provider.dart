import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/entities/testimony.dart';
import '../../domain/usecases/encourage_testimony_usecase.dart';
import '../../domain/usecases/get_prayer_requests_usecase.dart';
import '../../domain/usecases/get_testimonies_usecase.dart';
import '../../domain/usecases/toggle_pray_usecase.dart';
import 'prayer_requests_provider.dart';
import 'testimonies_provider.dart';

/// The latest prayer request and the latest testimony, for the home. Follows
/// what the member does with them in their own screens.
@lazySingleton
class HomeCommunityProvider extends ChangeNotifier {
  final GetPrayerRequestsUseCase _getRequests;
  final GetTestimoniesUseCase _getTestimonies;
  final TogglePrayUseCase _togglePray;
  final EncourageTestimonyUseCase _encourage;
  final PrayerRequestsProvider _prayerWall;
  final TestimoniesProvider _testimonyWall;

  HomeCommunityProvider(
    this._getRequests,
    this._getTestimonies,
    this._togglePray,
    this._encourage,
    this._prayerWall,
    this._testimonyWall,
  ) {
    _prayerWall.addListener(_followPrayers);
    _testimonyWall.addListener(_followTestimonies);
  }

  int? _memberId;
  PrayerRequest? _prayer;
  Testimony? _testimony;
  bool _praying = false;
  bool _encouraging = false;

  PrayerRequest? get prayer => _prayer;
  Testimony? get testimony => _testimony;
  bool get praying => _praying;
  bool get encouraging => _encouraging;

  /// Each one fails on its own: the home shows the other, or what it had.
  Future<void> load(int memberId) async {
    if (memberId != _memberId) {
      _memberId = memberId;
      _prayer = null;
      _testimony = null;
    }
    await Future.wait([_loadPrayer(memberId), _loadTestimony(memberId)]);
  }

  Future<void> _loadPrayer(int memberId) async {
    try {
      final page = await _getRequests(
        GetPrayerRequestsParams(memberId: memberId, status: 'active', perPage: 1),
      );
      if (memberId != _memberId) return;
      _prayer = page.items.firstOrNull;
      notifyListeners();
    } catch (e) {
      debugPrint('[Home] latest prayer request: $e');
    }
  }

  Future<void> _loadTestimony(int memberId) async {
    try {
      final items = await _getTestimonies(memberId: memberId);
      if (memberId != _memberId) return;
      _testimony = items.firstOrNull;
      notifyListeners();
    } catch (e) {
      debugPrint('[Home] latest testimony: $e');
    }
  }

  /// False when it could not be saved.
  Future<bool> togglePray() async {
    final memberId = _memberId;
    final request = _prayer;
    if (memberId == null || request == null || _praying) return true;
    _praying = true;
    notifyListeners();
    try {
      final updated = await _togglePray(id: request.id, memberId: memberId);
      if (_prayer?.id == updated.id) _prayer = updated;
      _prayerWall.applyUpdate(updated);
      return true;
    } catch (_) {
      return false;
    } finally {
      _praying = false;
      notifyListeners();
    }
  }

  /// False when it could not be saved.
  Future<bool> toggleEncourage() async {
    final memberId = _memberId;
    final shown = _testimony;
    if (memberId == null || shown == null || _encouraging) return true;
    _encouraging = true;
    notifyListeners();
    try {
      final updated = await _encourage(testimonyId: shown.id, memberId: memberId);
      if (_testimony?.id == updated.id) _testimony = updated;
      return true;
    } catch (_) {
      return false;
    } finally {
      _encouraging = false;
      notifyListeners();
    }
  }

  void _followPrayers() {
    final memberId = _memberId;
    final shown = _prayer;
    if (memberId == null) return;
    final newest = _prayerWall.wallItems.where((r) => r.isActive && !r.isPastoralOnly).firstOrNull;
    if (newest != null && newest.id > (shown?.id ?? 0)) {
      _prayer = newest;
      notifyListeners();
      return;
    }
    final same = shown == null ? null : _prayerWall.findById(shown.id);
    if (same == null || identical(same, shown)) return;
    _prayer = same.isActive ? same : null;
    notifyListeners();
    // Answered or archived: the one before takes its place.
    if (!same.isActive) _loadPrayer(memberId);
  }

  void _followTestimonies() {
    if (_memberId == null) return;
    final shown = _testimony;
    final next = _testimonyWall.wall
        .where((t) => t.status == 'approved' && t.id >= (shown?.id ?? 0))
        .firstOrNull;
    if (next == null || identical(next, shown)) return;
    _testimony = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _prayerWall.removeListener(_followPrayers);
    _testimonyWall.removeListener(_followTestimonies);
    super.dispose();
  }
}
