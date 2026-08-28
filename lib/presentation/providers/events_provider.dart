import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/public_event.dart';
import '../../domain/entities/public_registration_response.dart';
import '../../services/event_api_service.dart';

enum EventsStatus { initial, loading, loaded, error }

@injectable
class EventsProvider extends ChangeNotifier {
  final EventApiService _apiService;

  EventsProvider(this._apiService);

  EventsStatus _status = EventsStatus.initial;
  EventsStatus get status => _status;

  List<PublicEvent> _events = [];
  List<PublicEvent> get events => _events;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String _selectedCategory = 'Todos';
  String get selectedCategory => _selectedCategory;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  int? _filterChurchId;
  int? get filterChurchId => _filterChurchId;

  // Search & Categories list mapping to target_audience API values
  final List<String> categories = const [
    'Todos',
    'General',
    'Jóvenes',
    'Niños',
    'Hombres',
    'Mujeres',
    'Parejas',
    'Adultos Mayores',
  ];

  static const Map<String, String> _targetAudienceMap = {
    'General': 'general',
    'Jóvenes': 'youth',
    'Niños': 'kids',
    'Hombres': 'men',
    'Mujeres': 'women',
    'Parejas': 'couples',
    'Adultos Mayores': 'seniors',
  };

  // Member Lookup state
  bool _isLookingUpMember = false;
  bool get isLookingUpMember => _isLookingUpMember;

  Map<String, dynamic>? _memberLookupResult;
  Map<String, dynamic>? get memberLookupResult => _memberLookupResult;

  String? _memberLookupError;
  String? get memberLookupError => _memberLookupError;

  // Event Registration state
  bool _isRegistering = false;
  bool get isRegistering => _isRegistering;

  PublicRegistrationResponse? _lastRegistrationResponse;
  PublicRegistrationResponse? get lastRegistrationResponse =>
      _lastRegistrationResponse;

  String? _registrationError;
  String? get registrationError => _registrationError;

  Future<void> loadEvents({int? churchId, bool forceRefresh = false}) async {
    if (_filterChurchId != churchId) {
      _filterChurchId = churchId;
    }

    if (_events.isNotEmpty && !forceRefresh && _status == EventsStatus.loaded) {
      return;
    }

    _status = EventsStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final targetAudienceFilter = _targetAudienceMap[_selectedCategory];
      final result = await _apiService.fetchPublicEvents(
        churchId: _filterChurchId,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        targetAudience: targetAudienceFilter,
      );

      _events = result;
      _status = EventsStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _status = EventsStatus.error;
    }
    notifyListeners();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    loadEvents(forceRefresh: true);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    loadEvents(forceRefresh: true);
  }

  void clearMemberLookup() {
    _memberLookupResult = null;
    _memberLookupError = null;
    _isLookingUpMember = false;
    notifyListeners();
  }

  Future<bool> lookupMember(String documentNumber) async {
    if (documentNumber.trim().isEmpty) {
      _memberLookupError = 'Ingresa un número de documento válido.';
      notifyListeners();
      return false;
    }

    _isLookingUpMember = true;
    _memberLookupError = null;
    _memberLookupResult = null;
    notifyListeners();

    try {
      final res = await _apiService.lookupMemberByDocument(documentNumber);
      _memberLookupResult = res;
      _isLookingUpMember = false;
      notifyListeners();
      return true;
    } catch (e) {
      _memberLookupError = e.toString().replaceAll('Exception: ', '');
      _isLookingUpMember = false;
      notifyListeners();
      return false;
    }
  }

  Future<PublicRegistrationResponse?> registerForEvent({
    required int eventId,
    required bool isMember,
    String? documentNumber,
    int? memberId,
    String? fullName,
    String? email,
    String? phone,
  }) async {
    _isRegistering = true;
    _registrationError = null;
    _lastRegistrationResponse = null;
    notifyListeners();

    try {
      final payload = <String, dynamic>{
        'is_member': isMember,
        if (isMember) ...{
          'document_number': documentNumber,
          if (memberId != null) ...{'member_id': memberId},
        } else ...{
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'document_number': documentNumber,
        },
      };

      final response = await _apiService.registerForEvent(eventId, payload);
      _lastRegistrationResponse = response;
      _isRegistering = false;

      // Update registered count locally in events list
      final index = _events.indexWhere((e) => e.id == eventId);
      if (index != -1) {
        final current = _events[index];
        final updated = PublicEvent(
          id: current.id,
          title: current.title,
          description: current.description,
          category: current.category,
          startDate: current.startDate,
          endDate: current.endDate,
          status: current.status,
          location: current.location,
          locationType: current.locationType,
          meetingLink: current.meetingLink,
          targetAudience: current.targetAudience,
          isPaid: current.isPaid,
          price: current.price,
          currency: current.currency,
          requiresRegistration: current.requiresRegistration,
          maxCapacity: current.maxCapacity,
          registrationStartDate: current.registrationStartDate,
          registrationEndDate: current.registrationEndDate,
          allowGuestRegistration: current.allowGuestRegistration,
          isPublic: current.isPublic,
          registeredCount: current.registeredCount + 1,
          availableSpots: current.availableSpots != null
              ? (current.availableSpots! - 1).clamp(0, 99999)
              : null,
          isFull:
              current.maxCapacity != null &&
              (current.registeredCount + 1) >= current.maxCapacity!,
          isRegistrationOpen: current.isRegistrationOpen,
          church: current.church,
          imageUrl: current.imageUrl,
        );
        _events[index] = updated;
      }

      notifyListeners();
      return response;
    } catch (e) {
      _registrationError = e.toString().replaceAll('Exception: ', '');
      _isRegistering = false;
      notifyListeners();
      return null;
    }
  }

  // Filtered helper lists
  List<PublicEvent> get featuredEvents {
    if (_events.isEmpty) return [];
    return _events.take(5).toList();
  }
}
