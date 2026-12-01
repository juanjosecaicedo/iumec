import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/entities/daily_verse_my_assignment.dart';
import '../../domain/repositories/daily_verse_repository.dart';
import '../../domain/usecases/get_cached_daily_verse_video_usecase.dart';
import '../../domain/usecases/get_today_daily_verse_usecase.dart';
import '../../domain/usecases/record_daily_verse_view_usecase.dart';

@lazySingleton
class DailyVerseProvider extends ChangeNotifier {
  final GetTodayDailyVerseUseCase _getTodayDailyVerse;
  final RecordDailyVerseViewUseCase _recordDailyVerseView;
  final GetCachedDailyVerseVideoUseCase _getCachedDailyVerseVideo;
  final DailyVerseRepository? _repository;

  DailyVerseProvider(
    this._getTodayDailyVerse,
    this._recordDailyVerseView,
    this._getCachedDailyVerseVideo, [
    this._repository,
  ]);

  static const _viewerIdPrefKey = 'daily_verse_viewer_id';

  DailyVerseToday? _today;
  bool _loading = false;
  String? _error;
  String? _viewerIdentifier;
  String? _lastContextSignature;
  Future<void>? _pending;

  DailyVerseMyAssignmentResponse? _myAssignment;
  bool _assignmentLoading = false;
  String? _assignmentError;

  DailyVerseToday? get today => _today;
  bool get loading => _loading;
  String? get error => _error;
  bool get isOptedOut => _today?.isOptedOut ?? false;
  DailyVerse? get verse => _today?.verse;

  DailyVerseMyAssignmentResponse? get myAssignment => _myAssignment;
  DailyVerseMyAssignment? get activeAssignment => _myAssignment?.assignment;
  bool get hasActiveAssignment =>
      _myAssignment?.hasAssignment == true && _myAssignment?.assignment != null;
  bool get assignmentLoading => _assignmentLoading;
  String? get assignmentError => _assignmentError;

  /// Stable anonymous id of this device (shared by views, reactions and comments).
  Future<String> resolveViewerIdentifier() => _resolveViewerIdentifier();

  Future<String> _resolveViewerIdentifier() async {
    if (_viewerIdentifier != null) return _viewerIdentifier!;
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = prefs.getString(_viewerIdPrefKey);
      if (existing != null && existing.trim().isNotEmpty) {
        _viewerIdentifier = existing;
        return existing;
      }
      final rng = Random.secure();
      final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
      final generated = bytes
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      await prefs.setString(_viewerIdPrefKey, generated);
      _viewerIdentifier = generated;
      return generated;
    } catch (_) {
      _viewerIdentifier = 'app_${DateTime.now().microsecondsSinceEpoch}';
      return _viewerIdentifier!;
    }
  }

  Future<void> loadToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
    bool forceRefresh = false,
    bool silent = false,
  }) {
    // Callers that arrive while a request is running wait for it instead of
    // returning early, so a push never opens the verse that was in memory.
    final pending = _pending;
    if (pending != null) return pending;

    final signature = '$churchId|$memberId|$documentNumber';
    if (!forceRefresh &&
        _today != null &&
        _error == null &&
        _lastContextSignature == signature) {
      return Future<void>.value();
    }

    _lastContextSignature = signature;
    final request = _fetchToday(
      churchId: churchId,
      memberId: memberId,
      documentNumber: documentNumber,
      // A silent refresh (push, app resume) keeps the current verse on screen
      // and only replaces it once the new one arrives.
      quiet: silent && _today != null,
    );
    _pending = request;
    return request.whenComplete(() => _pending = null);
  }

  Future<void> _fetchToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
    required bool quiet,
  }) async {
    if (!quiet) {
      _loading = true;
      _error = null;
      notifyListeners();
    }

    try {
      _today = await _getTodayDailyVerse(
        GetTodayDailyVerseParams(
          churchId: churchId,
          memberId: memberId,
          documentNumber: documentNumber,
        ),
      );
      _error = null;
      final videoUrl = _today?.verse?.videoUrl;
      if ((_today?.verse?.hasVideo ?? false) &&
          videoUrl != null &&
          videoUrl.trim().isNotEmpty) {
        prefetchVideo(videoUrl);
      }
    } on Failure catch (f) {
      if (!quiet) _error = f.message;
    } catch (_) {
      if (!quiet) _error = 'No pudimos cargar el versículo del día.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> resolveVideoPath(String videoUrl) {
    return _getCachedDailyVerseVideo(videoUrl);
  }

  void prefetchVideo(String videoUrl) {
    if (videoUrl.trim().isEmpty) return;
    unawaited(
      _getCachedDailyVerseVideo(videoUrl, prefetchOnly: true).catchError((_) => null),
    );
  }

  void recordStoryOpen({
    required DailyVerse verse,
    required int storyIndex,
    required String sessionKey,
    int? memberId,
    String? documentNumber,
    int? churchId,
  }) {
    final metricsEnabled = _today?.appConfig.metricsEnabled ?? true;
    if (!metricsEnabled || verse.id <= 0) return;

    unawaited(
      _dispatchView(
        verse: verse,
        storyIndex: storyIndex,
        videoProgressPercent: 0,
        idempotencyKey: '${sessionKey}_s$storyIndex',
        memberId: memberId,
        documentNumber: documentNumber,
        churchId: churchId,
      ),
    );
  }

  void reportVideoProgress({
    required DailyVerse verse,
    required int progressPercent,
    int? memberId,
    String? documentNumber,
    int? churchId,
  }) {
    final metricsEnabled = _today?.appConfig.metricsEnabled ?? true;
    final clamped = progressPercent.clamp(0, 100);
    if (!metricsEnabled || verse.id <= 0 || clamped <= 0) return;

    unawaited(
      _dispatchView(
        verse: verse,
        storyIndex: 2,
        videoProgressPercent: clamped,
        idempotencyKey: null,
        memberId: memberId,
        documentNumber: documentNumber,
        churchId: churchId,
      ),
    );
  }

  Future<void> _dispatchView({
    required DailyVerse verse,
    required int storyIndex,
    required int videoProgressPercent,
    required String? idempotencyKey,
    int? memberId,
    String? documentNumber,
    int? churchId,
  }) async {
    try {
      final viewerId = memberId == null && (documentNumber == null || documentNumber.isEmpty)
          ? await _resolveViewerIdentifier()
          : null;

      await _recordDailyVerseView(
        RecordDailyVerseViewParams(
          verseId: verse.id,
          storyIndex: storyIndex,
          sourceType: verse.sourceType,
          memberId: memberId,
          documentNumber: documentNumber,
          churchId: churchId,
          viewerIdentifier: viewerId,
          videoProgressPercent: videoProgressPercent,
          idempotencyKey: idempotencyKey,
        ),
      );
    } catch (_) {
      // Non-blocking analytics: swallow network/server errors quietly
    }
  }

  Future<void> checkMyAssignment({
    int? churchId,
    int? memberId,
    String? documentNumber,
  }) async {
    if (_repository == null) return;
    if (memberId == null &&
        (documentNumber == null || documentNumber.trim().isEmpty)) {
      _myAssignment = null;
      notifyListeners();
      return;
    }

    _assignmentLoading = true;
    _assignmentError = null;
    notifyListeners();

    try {
      final res = await _repository.getMyAssignment(
        churchId: churchId,
        memberId: memberId,
        documentNumber: documentNumber,
      );
      _myAssignment = res;
    } catch (e) {
      _assignmentError = e.toString();
    } finally {
      _assignmentLoading = false;
      notifyListeners();
    }
  }

  Future<bool> respondMyAssignment({
    required String decision,
    String? reason,
    int? churchId,
    int? memberId,
    String? documentNumber,
  }) async {
    if (_repository == null || activeAssignment == null) return false;
    _assignmentLoading = true;
    notifyListeners();
    try {
      await _repository.respondAssignment(
        token: activeAssignment!.token,
        decision: decision,
        reason: reason,
      );
      await checkMyAssignment(
        churchId: churchId,
        memberId: memberId,
        documentNumber: documentNumber,
      );
      return true;
    } catch (e) {
      _assignmentError = e.toString();
      _assignmentLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> uploadVideoFile(String filePath) async {
    if (_repository == null || activeAssignment == null) return null;
    try {
      final res = await _repository.uploadVideoFile(
        token: activeAssignment!.token,
        filePath: filePath,
      );
      return res['video_path'] as String?;
    } catch (e) {
      _assignmentError = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<DailyVerse?> submitMyVerse(
    Map<String, dynamic> data, {
    int? churchId,
    int? memberId,
    String? documentNumber,
  }) async {
    if (_repository == null || activeAssignment == null) return null;
    _assignmentLoading = true;
    notifyListeners();
    try {
      final verse = await _repository.submitVerse(
        token: activeAssignment!.token,
        data: data,
      );
      await checkMyAssignment(
        churchId: churchId,
        memberId: memberId,
        documentNumber: documentNumber,
      );
      return verse;
    } catch (e) {
      _assignmentError = e.toString();
      _assignmentLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}

