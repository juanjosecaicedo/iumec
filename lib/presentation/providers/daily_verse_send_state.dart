import 'package:flutter/widgets.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/daily_verse_draft_validator.dart';
import '../../core/utils/summary_markup.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/entities/daily_verse_draft.dart';
import '../../domain/repositories/daily_verse_repository.dart';

/// Sending the daily verse form: everything is checked first; the server's
/// own errors then land on their fields and the form goes to their step.
mixin DailyVerseSendState on ChangeNotifier {
  DailyVerseRepository get repository;
  DailyVerseDraft get draft;
  TextEditingController get summary;
  Map<String, DailyVerseIssue> get issues;
  String get token;
  bool get uploading;
  int get step;
  set step(int value);
  Map<String, DailyVerseIssue> show({required int upTo});
  void onAssignmentGone();

  bool sending = false;
  DailyVerse? sent;
  String? error;

  Future<bool> send() async {
    if (sending || uploading) return false;
    if (show(upTo: DailyVerseFormSteps.send).isNotEmpty) {
      step = DailyVerseFormSteps.first(issues.keys);
      notifyListeners();
      return false;
    }
    sending = true;
    error = null;
    notifyListeners();
    try {
      final payload = draft.toPayload(summaryHtml: summaryMarkupToHtml(summary.text));
      sent = await repository.submitVerse(token: token, data: payload);
    } on GoneFailure {
      onAssignmentGone();
    } on ValidationFailure catch (f) {
      f.fieldErrors.forEach((k, v) => issues[k] = DailyVerseIssue(v.isEmpty ? f.message : v.first));
      if (issues.isEmpty) error = f.message;
      if (issues.isNotEmpty) step = DailyVerseFormSteps.first(issues.keys);
    } on Failure catch (f) {
      error = f.message;
    }
    sending = false;
    notifyListeners();
    return sent != null;
  }

}
