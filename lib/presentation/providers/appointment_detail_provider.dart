import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/usecases/cancel_appointment_usecase.dart';
import '../../domain/usecases/get_appointment_detail_usecase.dart';

enum DetailStatus { idle, loading, loaded, cancelling, cancelled, error }

@injectable
class AppointmentDetailProvider extends ChangeNotifier {
  final GetAppointmentDetailUseCase _getDetail;
  final CancelAppointmentUseCase _cancel;

  AppointmentDetailProvider(this._getDetail, this._cancel);

  Appointment? _appointment;
  DetailStatus _status = DetailStatus.idle;
  String? _error;

  Appointment? get appointment => _appointment;
  DetailStatus get status => _status;
  String? get error => _error;

  Future<void> load({required int id, required int memberId}) async {
    _status = DetailStatus.loading;
    _error = null;
    notifyListeners();
    try {
      _appointment = await _getDetail(id: id, memberId: memberId);
      _status = DetailStatus.loaded;
    } on ForbiddenFailure catch (f) {
      _status = DetailStatus.error;
      _error = f.message;
    } on ServerFailure catch (f) {
      _status = DetailStatus.error;
      _error = f.message;
    } on NetworkFailure catch (f) {
      _status = DetailStatus.error;
      _error = f.message;
    } catch (_) {
      _status = DetailStatus.error;
      _error = 'Error inesperado al cargar la cita.';
    } finally {
      notifyListeners();
    }
  }

  Future<bool> cancel({required int id, required int memberId}) async {
    _status = DetailStatus.cancelling;
    _error = null;
    notifyListeners();
    try {
      _appointment = await _cancel(id: id, memberId: memberId);
      _status = DetailStatus.cancelled;
      notifyListeners();
      return true;
    } on ForbiddenFailure catch (f) {
      _status = DetailStatus.loaded;
      _error = f.message;
    } on ValidationFailure catch (f) {
      _status = DetailStatus.loaded;
      _error = f.message;
    } on ServerFailure catch (f) {
      _status = DetailStatus.loaded;
      _error = f.message;
    } on NetworkFailure catch (f) {
      _status = DetailStatus.loaded;
      _error = f.message;
    } catch (_) {
      _status = DetailStatus.loaded;
      _error = 'Error inesperado al cancelar la cita.';
    } finally {
      notifyListeners();
    }
    return false;
  }
}
