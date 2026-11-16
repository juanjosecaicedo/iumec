import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/member_card.dart';
import '../../domain/usecases/get_digital_card_usecase.dart';

@lazySingleton
class DigitalCardProvider extends ChangeNotifier {
  final GetDigitalCardUseCase _getDigitalCard;
  DigitalCardProvider(this._getDigitalCard);

  MemberCard? _card;
  bool _loading = false;
  String? _error;
  int _secondsRemaining = 0;
  Timer? _timer;
  int? _activeMemberId;

  MemberCard? get card => _card;
  bool get loading => _loading;
  String? get error => _error;
  int get secondsRemaining => _secondsRemaining;

  Future<void> load(int memberId, {bool silent = false}) async {
    if (_loading) return;
    _activeMemberId = memberId;
    if (!silent) {
      _loading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final fetched = await _getDigitalCard(memberId: memberId);
      _card = fetched;
      _secondsRemaining = fetched.expiresInSeconds;
      _error = null;
      _startCountdown();
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar el carnet digital.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining <= 15 && _activeMemberId != null) {
        t.cancel();
        load(_activeMemberId!, silent: true);
        return;
      }
      _secondsRemaining--;
      notifyListeners();
    });
  }

  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    stopAutoRefresh();
    super.dispose();
  }
}
