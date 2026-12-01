import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/course_assessment.dart';
import '../../domain/usecases/get_assessment_result_usecase.dart';
import '../../domain/usecases/start_assessment_attempt_usecase.dart';
import '../../domain/usecases/submit_assessment_attempt_usecase.dart';
import 'safe_notifier_mixin.dart';

/// One attempt of an evaluation: one question at a time, answers kept on the
/// device until sent, and a countdown that sends them when time runs out.
@injectable
class AssessmentAttemptProvider extends ChangeNotifier with SafeNotifierMixin {
  final StartAssessmentAttemptUseCase _start;
  final SubmitAssessmentAttemptUseCase _submit;
  final GetAssessmentResultUseCase _getResult;

  AssessmentAttemptProvider(this._start, this._submit, this._getResult);

  AssessmentAttempt? _attempt;
  final Map<int, int?> _answers = {};
  int _index = 0;
  bool _loading = false;
  String? _error;
  bool _submitting = false;
  String? _submitError;
  AssessmentResult? _result;
  int? _remaining;
  Timer? _timer;

  AssessmentAttempt? get attempt => _attempt;
  int get index => _index;
  bool get loading => _loading;
  String? get error => _error;
  bool get submitting => _submitting;
  String? get submitError => _submitError;
  AssessmentResult? get result => _result;
  int? get remainingSeconds => _remaining;
  bool get timeIsUp => _remaining == 0;

  List<AssessmentQuestion> get questions => _attempt?.questions ?? const [];
  AssessmentQuestion? get current => questions.isEmpty ? null : questions[_index];
  bool get isLast => _index >= questions.length - 1;
  int? selectedFor(int questionId) => _answers[questionId];
  int get answeredCount => questions.where((q) => _answers[q.id] != null).length;
  List<int> get unansweredNumbers => [
        for (var i = 0; i < questions.length; i++)
          if (_answers[questions[i].id] == null) i + 1,
      ];

  Future<void> start(int assessmentId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _attempt = await _start(assessmentId);
      _index = 0;
      _answers.clear();
      _startClock(_attempt!.remainingSeconds);
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'No pudimos abrir la evaluación.';
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadResult(int attemptId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _result = await _getResult(attemptId);
    } on Failure catch (f) {
      _error = f.message;
    }
    _loading = false;
    notifyListeners();
  }

  void choose(int optionId) {
    final q = current;
    if (q == null || _submitting || timeIsUp) return;
    _answers[q.id] = optionId;
    notifyListeners();
  }

  void goTo(int index) {
    if (index < 0 || index >= questions.length) return;
    _index = index;
    notifyListeners();
  }

  /// Sends every answer; blanks score zero. Returns null on failure.
  Future<AssessmentResult?> submit() async {
    final attempt = _attempt;
    if (attempt == null || _submitting) return _result;
    _submitting = true;
    _submitError = null;
    notifyListeners();
    try {
      _result = await _submit(attempt.id, {for (final q in questions) q.id: _answers[q.id]});
      _timer?.cancel();
    } on Failure catch (f) {
      _submitError = f.message;
    }
    _submitting = false;
    notifyListeners();
    return _result;
  }

  void _startClock(int? seconds) {
    _timer?.cancel();
    _remaining = seconds;
    if (seconds == null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = (_remaining ?? 0) - 1;
      _remaining = left < 0 ? 0 : left;
      if (_remaining == 0) timer.cancel();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
