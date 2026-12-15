import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/entities/attendance_month.dart';
import '../../domain/entities/church_service.dart';
import '../../domain/usecases/get_churches_usecase.dart';

/// The "Mi asistencia" screen's own state: calendar or list, the month on
/// screen, the picked day, the list filter, and the weekly services of the
/// member's church (to mark the days there was a service).
@injectable
class AttendanceCalendarProvider extends ChangeNotifier {
  final GetChurchesUseCase _getChurches;

  AttendanceCalendarProvider(this._getChurches);

  AttendanceView _view = AttendanceView.calendar;
  AttendanceFilter _filter = AttendanceFilter.all;
  DateTime _month = AttendanceMonth.startOf(DateTime.now());
  DateTime _selected = _today();
  List<ChurchService> _services = const [];
  String? _servicesChurchId;
  bool _disposed = false;

  AttendanceView get view => _view;
  AttendanceFilter get filter => _filter;
  DateTime get month => _month;
  DateTime get selected => _selected;
  List<ChurchService> get services => _services;

  bool get isCurrentMonth {
    final now = DateTime.now();
    return _month.year == now.year && _month.month == now.month;
  }

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// Loads the weekly services of the member's church, once per church. The
  /// calendar works without them; it just can't mark the missed services.
  Future<void> loadServices(int? churchId) async {
    final id = churchId?.toString();
    if (id == null || id == _servicesChurchId) return;
    _servicesChurchId = id;
    try {
      final churches = await _getChurches();
      _services = churches.where((c) => c.id == id).firstOrNull?.services ?? const [];
      _notify();
    } catch (e) {
      _servicesChurchId = null;
      debugPrint('[AttendanceCalendar] $e');
    }
  }

  AttendanceMonth monthOf(List<Attendance> attendances) => AttendanceMonth.build(
        attendances: attendances,
        services: _services,
        month: _month,
        now: DateTime.now(),
      );

  void setView(AttendanceView v) => _set(() => _view = v);
  void setFilter(AttendanceFilter f) => _set(() => _filter = f);
  void select(DateTime day) => _set(() => _selected = day);

  void previousMonth() => _goTo(DateTime(_month.year, _month.month - 1));
  void nextMonth() => _goTo(DateTime(_month.year, _month.month + 1));
  void goToToday() {
    _month = AttendanceMonth.startOf(DateTime.now());
    _set(() => _selected = _today());
  }

  void _goTo(DateTime month) {
    _month = month;
    final today = _today();
    final inMonth = today.year == month.year && today.month == month.month;
    _set(() => _selected = inMonth ? today : month);
  }

  void _set(VoidCallback change) {
    change();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
