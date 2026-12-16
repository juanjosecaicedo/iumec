import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import '../../core/utils/daily_verse_draft_validator.dart';
import '../../core/utils/summary_markup.dart';
import '../../domain/entities/daily_verse_draft.dart';
import '../../domain/entities/daily_verse_my_assignment.dart';
import '../../domain/entities/daily_verse_video.dart';
import '../../domain/repositories/daily_verse_repository.dart';
import 'daily_verse_send_state.dart';
import 'daily_verse_video_state.dart';

/// The three-step daily verse form (verse and video, design, send), checked
/// step by step with the web's rules.
@injectable
class DailyVerseSubmitProvider extends ChangeNotifier with DailyVerseVideoState, DailyVerseSendState {
  @override
  final DailyVerseRepository repository;

  DailyVerseSubmitProvider(this.repository);

  late DailyVerseMyAssignment assignment;
  @override
  late DailyVerseConfig config;
  @override
  late DailyVerseDraft draft;
  @override
  final summary = TextEditingController();
  @override
  final Map<String, DailyVerseIssue> issues = {};
  @override
  int step = DailyVerseFormSteps.verse;
  bool gone = false;

  @override
  String get token => assignment.token;

  void start(DailyVerseMyAssignment assignment, DailyVerseConfig config) {
    this.assignment = assignment;
    this.config = config;
    final existing = assignment.existingVerse;
    final fonts = config.allowedFonts;
    draft = existing != null
        ? DailyVerseDraft.fromVerse(existing)
        : DailyVerseDraft(
            version: config.bibleVersions.isEmpty ? 'RVR1960' : config.bibleVersions.first,
            font: fonts.isEmpty || fonts.contains('sans') ? 'sans' : fonts.first,
          );
    summary.text = summaryHtmlToMarkup(existing?.summaryHtml);
  }

  void update(DailyVerseDraft next) {
    draft = next;
    // Errors already shown go away as soon as they are fixed.
    if (issues.isNotEmpty) {
      final found = _check();
      issues.removeWhere((k, _) => !found.containsKey(k));
    }
    notifyListeners();
  }

  /// Moves to [target]; going forward, only when the steps so far are valid.
  bool goTo(int target) {
    if (target > step && show(upTo: step).isNotEmpty) {
      notifyListeners();
      return false;
    }
    step = target.clamp(DailyVerseFormSteps.verse, DailyVerseFormSteps.send);
    notifyListeners();
    return true;
  }

  Map<String, DailyVerseIssue> _check() => validateDailyVerseDraft(draft, config, summaryMarkup: summary.text);

  /// Shows the errors of the steps up to [upTo] and returns them.
  @override
  Map<String, DailyVerseIssue> show({required int upTo}) {
    issues
      ..clear()
      ..addAll(_check()..removeWhere((k, _) => DailyVerseFormSteps.of(k) > upTo));
    return issues;
  }

  @override
  void onVideoUploaded(DailyVerseUploadedVideo? video) => draft = draft.withVideo(video);

  @override
  void onVideoRemoved() => draft = draft.copyWith(clearVideo: true);

  @override
  void onAssignmentGone() {
    gone = true;
    notifyListeners();
  }

  @override
  void dispose() {
    summary.dispose();
    super.dispose();
  }
}
