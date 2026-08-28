import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/booked_slot.dart';
import '../../domain/entities/create_appointment_params.dart';
import '../../domain/usecases/create_appointment_usecase.dart';
import '../../domain/usecases/get_appointment_categories_usecase.dart';
import '../../domain/usecases/get_available_slots_usecase.dart';

enum NewAppointmentStatus {
  idle,
  loadingCategories,
  ready,
  loadingSlots,
  submitting,
  success,
  error,
}

@injectable
class NewAppointmentProvider extends ChangeNotifier {
  final CreateAppointmentUseCase _create;
  final GetAppointmentCategoriesUseCase _getCategories;
  final GetAvailableSlotsUseCase _getSlots;

  NewAppointmentProvider(this._create, this._getCategories, this._getSlots);

  List<AppointmentCategory> _categories = [];
  AvailableSlotsResult? _slots;
  NewAppointmentStatus _status = NewAppointmentStatus.idle;
  String? _error;
  Map<String, List<String>> _fieldErrors = {};
  Appointment? _createdAppointment;

  List<AppointmentCategory> get categories => _categories;
  AvailableSlotsResult? get slots => _slots;
  NewAppointmentStatus get status => _status;
  String? get error => _error;
  Map<String, List<String>> get fieldErrors => _fieldErrors;
  Appointment? get createdAppointment => _createdAppointment;

  Future<void> loadCategories() async {
    _status = NewAppointmentStatus.loadingCategories;
    _error = null;
    notifyListeners();
    try {
      _categories = await _getCategories();
      _status = NewAppointmentStatus.ready;
    } on ServerFailure catch (f) {
      _status = NewAppointmentStatus.error;
      _error = f.message;
    } on NetworkFailure catch (f) {
      _status = NewAppointmentStatus.error;
      _error = f.message;
    } catch (_) {
      _status = NewAppointmentStatus.error;
      _error = 'Error al cargar las categorías.';
    } finally {
      notifyListeners();
    }
  }

  Future<void> loadSlots(String date, {int? assigneeId}) async {
    final prevStatus = _status;
    _status = NewAppointmentStatus.loadingSlots;
    notifyListeners();
    try {
      _slots = await _getSlots(date: date, assigneeId: assigneeId);
    } catch (_) {
      _slots = null;
    } finally {
      _status = prevStatus == NewAppointmentStatus.loadingSlots
          ? NewAppointmentStatus.ready
          : prevStatus;
      notifyListeners();
    }
  }

  Future<bool> submit(CreateAppointmentParams params) async {
    _status = NewAppointmentStatus.submitting;
    _error = null;
    _fieldErrors = {};
    notifyListeners();
    try {
      _createdAppointment = await _create(params);
      _status = NewAppointmentStatus.success;
      notifyListeners();
      return true;
    } on ValidationFailure catch (f) {
      _status = NewAppointmentStatus.ready;
      _error = f.message;
      _fieldErrors = f.fieldErrors;
    } on ServerFailure catch (f) {
      _status = NewAppointmentStatus.ready;
      _error = f.message;
    } on NetworkFailure catch (f) {
      _status = NewAppointmentStatus.ready;
      _error = f.message;
    } catch (_) {
      _status = NewAppointmentStatus.ready;
      _error = 'Error inesperado al crear la cita.';
    } finally {
      notifyListeners();
    }
    return false;
  }

  void reset() {
    _categories = [];
    _slots = null;
    _status = NewAppointmentStatus.idle;
    _error = null;
    _fieldErrors = {};
    _createdAppointment = null;
    notifyListeners();
  }
}
