import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/services/device_location_service.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/church_directory_entry.dart';
import '../../domain/entities/geo_point.dart';

/// The churches screen's own state: the filter, list or map, the member's
/// location and the church picked on the map. Loading and search stay in
/// [ChurchSelectorProvider].
@injectable
class ChurchesDirectoryProvider extends ChangeNotifier {
  final DeviceLocationService _location;

  ChurchesDirectoryProvider(this._location);

  ChurchesFilter _filter = ChurchesFilter.all;
  ChurchesView _view = ChurchesView.list;
  GeoPoint? _userPoint;
  bool _locating = false;
  bool _locationDenied = false;
  String? _selectedId;
  bool _disposed = false;

  ChurchesFilter get filter => _filter;
  ChurchesView get view => _view;
  GeoPoint? get userPoint => _userPoint;
  bool get locating => _locating;
  bool get locationDenied => _locationDenied;
  String? get selectedId => _selectedId;

  /// Uses the location without asking, if the member already allowed it.
  Future<void> init() async {
    final point = await _location.currentIfAllowed();
    if (point == null) return;
    _userPoint = point;
    _notify();
  }

  /// Asks for the location (showing the prompt if needed).
  Future<void> locate() async {
    if (_locating) return;
    _locating = true;
    _notify();
    final point = await _location.request();
    _locating = false;
    _locationDenied = point == null;
    if (point != null) _userPoint = point;
    _notify();
  }

  Future<void> setFilter(ChurchesFilter value) async {
    _filter = value;
    _notify();
    if (value == ChurchesFilter.nearby && _userPoint == null) await locate();
  }

  void setView(ChurchesView value) {
    _view = value;
    _notify();
  }

  void select(String? churchId) {
    _selectedId = churchId;
    _notify();
  }

  List<ChurchDirectoryEntry> entriesFor(List<Church> churches) =>
      ChurchDirectoryEntry.build(
        churches: churches,
        filter: _filter,
        now: DateTime.now(),
        from: _userPoint,
      );

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
