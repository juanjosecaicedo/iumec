import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/usecases/get_attendance_detail_usecase.dart';

enum AttendanceDetailStatus { idle, loading, loaded, error }

@injectable
class AttendanceDetailProvider extends ChangeNotifier {
  final GetAttendanceDetailUseCase _getDetail;

  AttendanceDetailProvider(this._getDetail);

  Attendance? _attendance;
  AttendanceDetailStatus _status = AttendanceDetailStatus.idle;
  String? _error;

  Attendance? get attendance => _attendance;
  AttendanceDetailStatus get status => _status;
  String? get error => _error;

  Future<void> load({required int id, required int memberId}) async {
    _status = AttendanceDetailStatus.loading;
    _error = null;
    notifyListeners();
    try {
      _attendance = await _getDetail(id: id, memberId: memberId);
      _status = AttendanceDetailStatus.loaded;
    } on ForbiddenFailure catch (f) {
      _status = AttendanceDetailStatus.error;
      _error = f.message;
    } on NotFoundFailure catch (f) {
      _status = AttendanceDetailStatus.error;
      _error = f.message;
    } on ServerFailure catch (f) {
      _status = AttendanceDetailStatus.error;
      _error = f.message;
    } on NetworkFailure catch (f) {
      _status = AttendanceDetailStatus.error;
      _error = f.message;
    } catch (_) {
      _status = AttendanceDetailStatus.error;
      _error = 'Error inesperado al cargar la asistencia.';
    } finally {
      notifyListeners();
    }
  }
}
