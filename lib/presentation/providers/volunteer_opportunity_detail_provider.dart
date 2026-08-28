import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/create_volunteer_enrollment_params.dart';
import '../../domain/entities/volunteer_enrollment.dart';
import '../../domain/entities/volunteer_opportunity.dart';
import '../../domain/usecases/create_volunteer_enrollment_usecase.dart';
import '../../domain/usecases/get_volunteer_opportunity_detail_usecase.dart';

enum DetailStatus { idle, loading, loaded, enrolling, enrolled, error }

@injectable
class VolunteerOpportunityDetailProvider extends ChangeNotifier {
  final GetVolunteerOpportunityDetailUseCase _getDetail;
  final CreateVolunteerEnrollmentUseCase _createEnrollment;

  VolunteerOpportunityDetailProvider(this._getDetail, this._createEnrollment);

  VolunteerOpportunity? _opportunity;
  VolunteerEnrollment? _createdEnrollment;
  DetailStatus _status = DetailStatus.idle;
  String? _error;
  Map<String, List<String>> _fieldErrors = {};

  VolunteerOpportunity? get opportunity => _opportunity;
  VolunteerEnrollment? get createdEnrollment => _createdEnrollment;
  DetailStatus get status => _status;
  String? get error => _error;
  Map<String, List<String>> get fieldErrors => _fieldErrors;

  Future<void> load({required int id, required int memberId}) async {
    _status = DetailStatus.loading;
    _error = null;
    notifyListeners();
    try {
      _opportunity = await _getDetail(id: id, memberId: memberId);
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
      _error = 'Error inesperado al cargar la oportunidad.';
    } finally {
      notifyListeners();
    }
  }

  Future<bool> enroll(CreateVolunteerEnrollmentParams params) async {
    _status = DetailStatus.enrolling;
    _error = null;
    _fieldErrors = {};
    notifyListeners();
    try {
      _createdEnrollment = await _createEnrollment(params);
      _status = DetailStatus.enrolled;
      notifyListeners();
      return true;
    } on ValidationFailure catch (f) {
      _status = DetailStatus.loaded;
      _error = f.message;
      _fieldErrors = f.fieldErrors;
    } on NotFoundFailure catch (f) {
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
      _error = 'Error inesperado al crear la vinculación.';
    } finally {
      notifyListeners();
    }
    return false;
  }
}
