import 'package:material_ui/material_ui.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/public_event.dart';
import '../../domain/usecases/get_church_planning_usecase.dart';

@injectable
class ChurchPlanningProvider extends ChangeNotifier {
  final GetChurchPlanningUseCase _getChurchPlanning;

  ChurchPlanningProvider(this._getChurchPlanning);

  bool _loading = false;
  String? _error;
  bool _enabled = true;
  String? _statusMessage;
  List<String> _visibleStatuses = [];
  List<PublicEvent> _events = [];

  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  bool get loading => _loading;
  String? get error => _error;
  bool get enabled => _enabled;
  String? get statusMessage => _statusMessage;
  List<String> get visibleStatuses => _visibleStatuses;
  List<PublicEvent> get events => _events;
  DateTime get displayedMonth => _displayedMonth;
  DateTime get selectedDate => _selectedDate;

  void initDates() {
    final now = DateTime.now();
    _displayedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  Future<void> loadPlanning({
    required int churchId,
    required String documentNumber,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _getChurchPlanning(
        churchId: churchId,
        documentNumber: documentNumber,
        year: _displayedMonth.year,
        month: _displayedMonth.month,
      );

      _enabled = result.enabled;
      _visibleStatuses = result.visibleStatuses;
      _events = result.events;
      _statusMessage = result.message;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> nextMonth({
    required int churchId,
    required String documentNumber,
  }) async {
    _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 1);
    _selectedDate = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    await loadPlanning(churchId: churchId, documentNumber: documentNumber);
  }

  Future<void> prevMonth({
    required int churchId,
    required String documentNumber,
  }) async {
    _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1, 1);
    _selectedDate = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    await loadPlanning(churchId: churchId, documentNumber: documentNumber);
  }

  Future<void> setMonth(
    int month,
    int year, {
    required int churchId,
    required String documentNumber,
  }) async {
    _displayedMonth = DateTime(year, month, 1);
    _selectedDate = DateTime(year, month, 1);
    await loadPlanning(churchId: churchId, documentNumber: documentNumber);
  }

  void selectDate(DateTime date) {
    _selectedDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  bool isSelectedDay(DateTime day) {
    return _selectedDate.year == day.year &&
        _selectedDate.month == day.month &&
        _selectedDate.day == day.day;
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<PublicEvent> get eventsForSelectedDate {
    return eventsForDay(_selectedDate);
  }

  List<PublicEvent> eventsForDay(DateTime day) {
    final target = DateTime(day.year, day.month, day.day);
    return _events.where((event) {
      final start = DateTime(
        event.startDate.year,
        event.startDate.month,
        event.startDate.day,
      );
      if (event.endDate != null) {
        final end = DateTime(
          event.endDate!.year,
          event.endDate!.month,
          event.endDate!.day,
        );
        return (target.isAfter(start) || target.isAtSameMomentAs(start)) &&
            (target.isBefore(end) || target.isAtSameMomentAs(end));
      }
      return isSameDay(start, target);
    }).toList();
  }

  bool hasEventsOnDay(DateTime day) {
    return eventsForDay(day).isNotEmpty;
  }
}

