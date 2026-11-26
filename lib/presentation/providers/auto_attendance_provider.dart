import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../core/services/push_notification_service.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/entities/auto_attendance_context.dart';
import '../../domain/usecases/auto_check_in_attendance_usecase.dart';
import '../../domain/usecases/get_auto_attendance_context_usecase.dart';
import 'my_attendances_provider.dart';

enum AutoAttendanceMonitorStatus {
  idle,
  loadingContext,
  disabled,
  noPendingToday,
  permissionDenied,
  monitoring,
  checkedIn,
  error,
}

@lazySingleton
class AutoAttendanceProvider extends ChangeNotifier with WidgetsBindingObserver {
  final GetAutoAttendanceContextUseCase _getAutoContext;
  final AutoCheckInAttendanceUseCase _autoCheckIn;
  final MyAttendancesProvider _myAttendances;
  final PushNotificationService _pushService;
  final http.Client _httpClient;

  AutoAttendanceProvider(
    this._getAutoContext,
    this._autoCheckIn,
    this._myAttendances,
    this._pushService,
    this._httpClient,
  ) {
    WidgetsBinding.instance.addObserver(this);
  }

  AutoAttendanceContext? _contextData;
  AutoAttendanceMonitorStatus _status = AutoAttendanceMonitorStatus.idle;
  int? _activeMemberId;
  int? _activeChurchId;
  bool _checkingPosition = false;
  double? _lastDistanceMeters;
  List<Attendance> _autoRegisteredToday = [];
  StreamSubscription<Position>? _positionSub;
  Timer? _scheduleWakeupTimer;
  final Map<int, (double, double)> _geocodedEvents = {};

  AutoAttendanceContext? get contextData => _contextData;
  AutoAttendanceMonitorStatus get status => _status;
  double? get lastDistanceMeters => _lastDistanceMeters;
  List<Attendance> get autoRegisteredToday =>
      List.unmodifiable(_autoRegisteredToday);
  AutoAttendanceChurchContext? get church => _contextData?.church;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _activeMemberId != null) {
      if (_status == AutoAttendanceMonitorStatus.permissionDenied ||
          _status == AutoAttendanceMonitorStatus.error) {
        refreshContextAndEvaluate();
      } else if (_status == AutoAttendanceMonitorStatus.monitoring) {
        _scheduleNextWindowWakeup();
        checkCurrentLocationNow();
      }
    }
  }

  Future<void> syncMemberSession(int? memberId, {int? churchId}) async {
    if (memberId == null) {
      await stopMonitoring();
      return;
    }
    if (_activeMemberId == memberId &&
        _activeChurchId == churchId &&
        _contextData != null) {
      return;
    }
    _activeMemberId = memberId;
    _activeChurchId = churchId;
    await refreshContextAndEvaluate();
  }

  Future<void> refreshContextAndEvaluate() async {
    final memberId = _activeMemberId;
    if (memberId == null) return;

    _status = AutoAttendanceMonitorStatus.loadingContext;
    notifyListeners();

    try {
      _contextData = await _getAutoContext(memberId: memberId);
      await _resolveMissingEventCoordinates(_contextData!);

      if (!_contextData!.enabled) {
        await _cancelStream();
        _status = AutoAttendanceMonitorStatus.disabled;
        notifyListeners();
        return;
      }

      if (!_contextData!.hasPendingTargetsToday) {
        await _cancelStream();
        _status = _autoRegisteredToday.isNotEmpty
            ? AutoAttendanceMonitorStatus.checkedIn
            : AutoAttendanceMonitorStatus.noPendingToday;
        notifyListeners();
        return;
      }

      final hasPerm = await _ensureLocationPermission();
      if (!hasPerm) {
        _status = AutoAttendanceMonitorStatus.permissionDenied;
        notifyListeners();
        return;
      }

      _status = AutoAttendanceMonitorStatus.monitoring;
      notifyListeners();

      _scheduleNextWindowWakeup();
      await _startPositionMonitoring();
      await checkCurrentLocationNow();
    } catch (_) {
      _status = AutoAttendanceMonitorStatus.error;
      notifyListeners();
    }
  }

  void _scheduleNextWindowWakeup() {
    _scheduleWakeupTimer?.cancel();
    _scheduleWakeupTimer = null;
    final ctx = _contextData;
    if (ctx == null || !ctx.enabled) return;

    final nextStart = ctx.nextWindowStartAfter(DateTime.now());
    if (nextStart == null) return;

    final delay = nextStart.difference(DateTime.now()) + const Duration(seconds: 2);
    if (delay.isNegative) return;

    _scheduleWakeupTimer = Timer(delay, () {
      notifyListeners();
      checkCurrentLocationNow();
      _scheduleNextWindowWakeup();
    });
  }

  Future<void> checkCurrentLocationNow() async {
    if (_checkingPosition || _activeMemberId == null) return;
    final ctx = _contextData;
    if (ctx == null || !ctx.enabled || !ctx.hasPendingTargetsToday) return;

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      await _evaluatePosition(pos);
    } catch (e) {
      debugPrint('[AutoAttendance] getCurrentPosition error: $e');
    }
  }

  Future<void> _startPositionMonitoring() async {
    await _cancelStream();
    try {
      const settings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 15,
      );
      _positionSub = Geolocator.getPositionStream(
        locationSettings: settings,
      ).listen(_evaluatePosition, onError: (_) {});
    } catch (e) {
      debugPrint('[AutoAttendance] position stream error: $e');
    }
  }

  Future<void> _evaluatePosition(Position pos) async {
    if (_checkingPosition || _activeMemberId == null) return;
    final ctx = _contextData;
    if (ctx == null || !ctx.enabled || !ctx.hasPendingTargetsToday) return;

    _checkingPosition = true;
    try {
      final now = DateTime.now();
      final radius = ctx.radiusMeters.toDouble();
      double? closest;
      bool withinActiveTarget = false;

      if (ctx.servicesEnabled &&
          ctx.pendingServicesToday.isNotEmpty &&
          ctx.church != null &&
          ctx.church!.hasCoordinates) {
        final d = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          ctx.church!.latitude!,
          ctx.church!.longitude!,
        );
        closest = d;
        final activeServices = ctx.activeServicesAt(now);
        if (activeServices.isNotEmpty && d <= radius) {
          withinActiveTarget = true;
        }
      }

      if (ctx.eventsEnabled && ctx.pendingEventsToday.isNotEmpty) {
        for (final ev in ctx.pendingEventsToday) {
          final coords = _coordsForEvent(ev, ctx.church);
          if (coords == null) continue;
          final d = Geolocator.distanceBetween(
            pos.latitude,
            pos.longitude,
            coords.$1,
            coords.$2,
          );
          if (closest == null || d < closest) closest = d;
          if (ev.isActiveAt(now, earlyMinutes: ctx.earlyArrivalMinutes) &&
              d <= radius) {
            withinActiveTarget = true;
          }
        }
      }

      _lastDistanceMeters = closest;
      notifyListeners();

      if (withinActiveTarget) {
        final res = await _autoCheckIn(
          memberId: _activeMemberId!,
          latitude: pos.latitude,
          longitude: pos.longitude,
        );
        if (res.registeredCount > 0) {
          _autoRegisteredToday = [
            ...res.attendances,
            ..._autoRegisteredToday,
          ];
          _status = AutoAttendanceMonitorStatus.checkedIn;
          notifyListeners();

          final titles = res.attendances.map((a) => a.title).join(', ');
          await _pushService.showLocalNotification(
            title: '¡Asistencia registrada automáticamente!',
            body: 'Se registró tu asistencia en: $titles',
          );
          await _myAttendances.refresh(_activeMemberId!);
          await refreshContextAndEvaluate();
        }
      }
    } catch (e) {
      debugPrint('[AutoAttendance] evaluatePosition error: $e');
    } finally {
      _checkingPosition = false;
    }
  }

  (double, double)? _coordsForEvent(
    AutoAttendanceEventTarget ev,
    AutoAttendanceChurchContext? church,
  ) {
    if (ev.latitude != null && ev.longitude != null) {
      return (ev.latitude!, ev.longitude!);
    }
    if (_geocodedEvents.containsKey(ev.id)) {
      return _geocodedEvents[ev.id];
    }
    if (church != null && church.hasCoordinates) {
      return (church.latitude!, church.longitude!);
    }
    return null;
  }

  Future<void> _resolveMissingEventCoordinates(
    AutoAttendanceContext ctx,
  ) async {
    for (final ev in ctx.pendingEventsToday) {
      if (ev.hasCoordinates || _geocodedEvents.containsKey(ev.id)) continue;
      final address = ev.location?.trim();
      if (address == null || address.isEmpty) continue;
      try {
        final uri = Uri.parse(
          'https://nominatim.openstreetmap.org/search',
        ).replace(
          queryParameters: {'format': 'json', 'limit': '1', 'q': address},
        );
        final res = await _httpClient.get(
          uri,
          headers: const {
            'Accept': 'application/json',
            'User-Agent': 'IUMEC-Mobile-AutoAttendance/1.0',
          },
        );
        if (res.statusCode == 200) {
          final list = jsonDecode(res.body);
          if (list is List && list.isNotEmpty && list.first is Map) {
            final item = list.first as Map;
            final lat = double.tryParse(item['lat']?.toString() ?? '');
            final lon = double.tryParse(item['lon']?.toString() ?? '');
            if (lat != null && lon != null) {
              _geocodedEvents[ev.id] = (lat, lon);
            }
          }
        }
      } catch (_) {}
    }
  }

  Future<bool> _ensureLocationPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (_) {
      return false;
    }
  }

  Future<void> _cancelStream() async {
    _scheduleWakeupTimer?.cancel();
    _scheduleWakeupTimer = null;
    await _positionSub?.cancel();
    _positionSub = null;
  }

  Future<void> stopMonitoring() async {
    await _cancelStream();
    _activeMemberId = null;
    _activeChurchId = null;
    _contextData = null;
    _lastDistanceMeters = null;
    _autoRegisteredToday = [];
    _status = AutoAttendanceMonitorStatus.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scheduleWakeupTimer?.cancel();
    _positionSub?.cancel();
    super.dispose();
  }
}
