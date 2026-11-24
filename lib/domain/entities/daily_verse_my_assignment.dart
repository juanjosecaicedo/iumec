import 'daily_verse.dart';

class BibleBookOption {
  final String value;
  final String label;

  const BibleBookOption({
    required this.value,
    required this.label,
  });

  factory BibleBookOption.fromJson(Map<String, dynamic> json) {
    return BibleBookOption(
      value: json['value'] as String? ?? '',
      label: json['label'] as String? ?? json['value'] as String? ?? '',
    );
  }
}

class DailyVerseConfig {
  final List<String> bibleVersions;
  final List<BibleBookOption> bibleBooks;
  final int maxLength;
  final int summaryMaxLength;
  final bool videoRequired;
  final int videoMaxDurationSeconds;
  final int videoMaxSizeMb;
  final List<String> videoAllowedFormats;
  final List<String> allowedColors;
  final List<String> allowedFonts;
  final String? guidelines;

  const DailyVerseConfig({
    this.bibleVersions = const ['RVR1960', 'NVI', 'DHH', 'TLA'],
    this.bibleBooks = const [],
    this.maxLength = 500,
    this.summaryMaxLength = 5000,
    this.videoRequired = false,
    this.videoMaxDurationSeconds = 180,
    this.videoMaxSizeMb = 150,
    this.videoAllowedFormats = const ['mp4', 'mov', 'webm'],
    this.allowedColors = const [],
    this.allowedFonts = const ['sans', 'serif', 'display', 'mono'],
    this.guidelines,
  });
}

class DailyVerseMyAssignment {
  final int id;
  final String assignedDate;
  final String status;
  final String statusLabel;
  final String token;
  final String tokenPurpose;
  final String? responseDeadlineAt;
  final String? uploadDeadlineAt;
  final String? changesRequestedReason;
  final DailyVerse? existingVerse;

  const DailyVerseMyAssignment({
    required this.id,
    required this.assignedDate,
    required this.status,
    required this.statusLabel,
    required this.token,
    required this.tokenPurpose,
    this.responseDeadlineAt,
    this.uploadDeadlineAt,
    this.changesRequestedReason,
    this.existingVerse,
  });

  bool get isNotified => status == 'notified';
  bool get isAccepted => status == 'accepted';
  bool get isChangesRequested => status == 'changes_requested';
  bool get isSubmitted => status == 'submitted';
  bool get canSubmitContent => isAccepted || isChangesRequested || isSubmitted;
}

class DailyVerseMyAssignmentResponse {
  final bool hasAssignment;
  final DailyVerseMyAssignment? assignment;
  final DailyVerseConfig? config;

  const DailyVerseMyAssignmentResponse({
    required this.hasAssignment,
    this.assignment,
    this.config,
  });
}
