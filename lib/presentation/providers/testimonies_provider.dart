import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/testimony.dart';
import '../../domain/usecases/create_testimony_usecase.dart';
import '../../domain/usecases/encourage_testimony_usecase.dart';
import '../../domain/usecases/get_testimonies_usecase.dart';

@lazySingleton
class TestimoniesProvider extends ChangeNotifier {
  final GetTestimoniesUseCase _getTestimonies;
  final CreateTestimonyUseCase _createTestimony;
  final EncourageTestimonyUseCase _encourage;

  TestimoniesProvider(
    this._getTestimonies,
    this._createTestimony,
    this._encourage,
  );

  List<Testimony> _wall = [];
  bool _wallLoading = false;
  String? _wallError;

  List<Testimony> _mine = [];
  bool _mineLoading = false;
  String? _mineError;

  bool _submitting = false;
  String? _actionError;

  List<Testimony> get wall => _wall;
  bool get wallLoading => _wallLoading;
  String? get wallError => _wallError;

  List<Testimony> get mine => _mine;
  bool get mineLoading => _mineLoading;
  String? get mineError => _mineError;

  bool get submitting => _submitting;
  String? get actionError => _actionError;

  Future<void> loadWall(int memberId) async {
    if (_wallLoading) return;
    _wallLoading = true;
    _wallError = null;
    notifyListeners();
    try {
      _wall = await _getTestimonies(memberId: memberId);
    } on Failure catch (f) {
      _wallError = f.message;
    } catch (_) {
      _wallError = 'Error inesperado al cargar los testimonios.';
    } finally {
      _wallLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMine(int memberId) async {
    if (_mineLoading) return;
    _mineLoading = true;
    _mineError = null;
    notifyListeners();
    try {
      _mine = await _getTestimonies(memberId: memberId, mine: true);
    } on Failure catch (f) {
      _mineError = f.message;
    } catch (_) {
      _mineError = 'Error inesperado al cargar tus testimonios.';
    } finally {
      _mineLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTestimony(CreateTestimonyParams params) async {
    if (_submitting) return false;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      final created = await _createTestimony(params);
      _mine = [created, ..._mine];
      // Published at once when the church approves testimonies automatically.
      if (created.status == 'approved') _wall = [created, ..._wall];
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (_) {
      _actionError = 'No se pudo compartir tu testimonio.';
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<void> toggleEncourage({
    required int testimonyId,
    required int memberId,
  }) async {
    try {
      final updated = await _encourage(
        testimonyId: testimonyId,
        memberId: memberId,
      );
      _wall = [
        for (final t in _wall) t.id == updated.id ? updated : t,
      ];
      _mine = [
        for (final t in _mine) t.id == updated.id ? updated : t,
      ];
      notifyListeners();
    } catch (_) {}
  }
}
