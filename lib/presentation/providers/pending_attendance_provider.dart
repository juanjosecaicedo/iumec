import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/entities/create_attendance_params.dart';
import '../../domain/usecases/create_attendance_usecase.dart';
import '../../domain/usecases/get_pending_events_usecase.dart';
import '../../domain/usecases/get_pending_services_usecase.dart';

enum PendingAttendanceStatus { idle, loading, loaded, error }

enum RegisterAttendanceStatus { idle, submitting, success, error }

@injectable
class PendingAttendanceProvider extends ChangeNotifier {
  final GetPendingEventsUseCase _getPendingEvents;
  final GetPendingServicesUseCase _getPendingServices;
  final CreateAttendanceUseCase _createAttendance;

  PendingAttendanceProvider(
    this._getPendingEvents,
    this._getPendingServices,
    this._createAttendance,
  );

  AttendanceTargetType? _type;
  PendingAttendanceStatus _status = PendingAttendanceStatus.idle;
  String? _error;
  List<PendingEvent> _events = [];
  List<PendingService> _services = [];

  RegisterAttendanceStatus _registerStatus = RegisterAttendanceStatus.idle;
  String? _registerError;

  AttendanceTargetType? get type => _type;
  PendingAttendanceStatus get status => _status;
  String? get error => _error;
  List<PendingEvent> get events => _events;
  List<PendingService> get services => _services;
  RegisterAttendanceStatus get registerStatus => _registerStatus;
  String? get registerError => _registerError;

  Future<void> selectType(
    AttendanceTargetType type, {
    required int memberId,
  }) async {
    _type = type;
    _status = PendingAttendanceStatus.loading;
    _error = null;
    notifyListeners();
    try {
      if (type == AttendanceTargetType.event) {
        _events = await _getPendingEvents(memberId: memberId);
      } else {
        _services = await _getPendingServices(memberId: memberId);
      }
      _status = PendingAttendanceStatus.loaded;
    } on ServerFailure catch (f) {
      _status = PendingAttendanceStatus.error;
      _error = f.message;
    } on NetworkFailure catch (f) {
      _status = PendingAttendanceStatus.error;
      _error = f.message;
    } catch (_) {
      _status = PendingAttendanceStatus.error;
      _error = 'Error inesperado al cargar la lista.';
    } finally {
      notifyListeners();
    }
  }

  Future<bool> register({
    required int memberId,
    int? eventId,
    int? serviceId,
    DateTime? date,
  }) async {
    _registerStatus = RegisterAttendanceStatus.submitting;
    _registerError = null;
    notifyListeners();
    try {
      await _createAttendance(
        CreateAttendanceParams(
          memberId: memberId,
          eventId: eventId,
          serviceId: serviceId,
          date: date,
        ),
      );
      _registerStatus = RegisterAttendanceStatus.success;
      notifyListeners();
      return true;
    } on ValidationFailure catch (f) {
      _registerStatus = RegisterAttendanceStatus.error;
      _registerError = f.message;
    } on ForbiddenFailure catch (f) {
      _registerStatus = RegisterAttendanceStatus.error;
      _registerError = f.message;
    } on ServerFailure catch (f) {
      _registerStatus = RegisterAttendanceStatus.error;
      _registerError = f.message;
    } on NetworkFailure catch (f) {
      _registerStatus = RegisterAttendanceStatus.error;
      _registerError = f.message;
    } catch (_) {
      _registerStatus = RegisterAttendanceStatus.error;
      _registerError = 'Error inesperado al registrar la asistencia.';
    } finally {
      notifyListeners();
    }
    return false;
  }

  void reset() {
    _type = null;
    _status = PendingAttendanceStatus.idle;
    _error = null;
    _events = [];
    _services = [];
    _registerStatus = RegisterAttendanceStatus.idle;
    _registerError = null;
    notifyListeners();
  }
}
