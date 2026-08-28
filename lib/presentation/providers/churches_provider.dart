import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/church.dart';
import '../../domain/usecases/get_churches_usecase.dart';

@lazySingleton
class ChurchesProvider extends ChangeNotifier {
  final GetChurchesUseCase _getChurches;

  ChurchesProvider(this._getChurches);

  List<Church> _churches = [];
  bool _loading = false;
  String? _error;

  List<Church> get churches => _churches;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadChurches() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _churches = await _getChurches();
    } on ServerFailure catch (f) {
      _error = f.message;
    } on NetworkFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar las iglesias';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
