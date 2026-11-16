import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/my_event_registration.dart';
import '../../services/event_api_service.dart';

enum MyEventRegistrationsStatus { initial, loading, loaded, error }

@injectable
class MyEventRegistrationsProvider extends ChangeNotifier {
  final EventApiService _apiService;

  MyEventRegistrationsProvider(this._apiService);

  MyEventRegistrationsStatus _status = MyEventRegistrationsStatus.initial;
  MyEventRegistrationsStatus get status => _status;

  List<MyEventRegistration> _registrations = [];
  List<MyEventRegistration> get registrations => _registrations;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchRegistrations(
    String documentNumber, {
    bool forceRefresh = false,
  }) async {
    if (documentNumber.trim().isEmpty) return;

    if (!forceRefresh &&
        _status == MyEventRegistrationsStatus.loaded &&
        _registrations.isNotEmpty) {
      return;
    }

    _status = MyEventRegistrationsStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final list = await _apiService.fetchMemberEventRegistrations(
        documentNumber,
      );
      _registrations = list;
      _status = MyEventRegistrationsStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _status = MyEventRegistrationsStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<String?> cancelRegistration({
    required int registrationId,
    required String documentNumber,
  }) async {
    try {
      final updated = await _apiService.cancelEventRegistration(
        registrationId: registrationId,
        documentNumber: documentNumber,
      );
      _registrations = [
        for (final r in _registrations) r.id == updated.id ? updated : r,
      ];
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }
}
