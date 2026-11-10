import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/volunteering_config.dart';
import '../../domain/usecases/get_volunteering_config_usecase.dart';

/// Holds volunteering configuration from `GET /api/v1/configurations`, in-memory
/// only with a short TTL: an admin can flip these flags anytime, so unlike
/// [AppConfigProvider] this is not persisted to SharedPreferences and gets
/// refreshed whenever the member re-enters the Voluntariado tab.
@lazySingleton
class VolunteeringConfigProvider extends ChangeNotifier {
  final GetVolunteeringConfigUseCase _getConfig;
  VolunteeringConfigProvider(this._getConfig);

  VolunteeringConfig? _config;
  bool _loading = false;
  String? _error;
  DateTime? _loadedAt;

  VolunteeringConfig? get config => _config;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> ensureLoaded({Duration ttl = const Duration(minutes: 2)}) async {
    if (_loading) return;
    if (_loadedAt != null && DateTime.now().difference(_loadedAt!) < ttl) {
      return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _config = await _getConfig();
      _loadedAt = DateTime.now();
    } on ServerFailure catch (f) {
      _error = f.message;
    } on NetworkFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar la configuración de voluntariado.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
