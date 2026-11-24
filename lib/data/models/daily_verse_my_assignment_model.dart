import '../../domain/entities/daily_verse_my_assignment.dart';
import 'daily_verse_model.dart';

class DailyVerseMyAssignmentModel extends DailyVerseMyAssignment {
  const DailyVerseMyAssignmentModel({
    required super.id,
    required super.assignedDate,
    required super.status,
    required super.statusLabel,
    required super.token,
    required super.tokenPurpose,
    super.responseDeadlineAt,
    super.uploadDeadlineAt,
    super.changesRequestedReason,
    super.existingVerse,
  });

  factory DailyVerseMyAssignmentModel.fromJson(Map<String, dynamic> json) {
    return DailyVerseMyAssignmentModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      assignedDate: json['assigned_date'] as String? ?? '',
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      token: json['token'] as String? ?? '',
      tokenPurpose: json['token_purpose'] as String? ?? '',
      responseDeadlineAt: json['response_deadline_at'] as String?,
      uploadDeadlineAt: json['upload_deadline_at'] as String?,
      changesRequestedReason: json['changes_requested_reason'] as String?,
      existingVerse: json['existing_verse'] is Map<String, dynamic>
          ? DailyVerseModel.fromJson(json['existing_verse'] as Map<String, dynamic>)
          : null,
    );
  }
}

class DailyVerseConfigModel extends DailyVerseConfig {
  const DailyVerseConfigModel({
    super.bibleVersions,
    super.bibleBooks,
    super.maxLength,
    super.summaryMaxLength,
    super.videoRequired,
    super.videoMaxDurationSeconds,
    super.videoMaxSizeMb,
    super.videoAllowedFormats,
    super.allowedColors,
    super.allowedFonts,
    super.guidelines,
  });

  factory DailyVerseConfigModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DailyVerseConfigModel();

    final rawBooks = json['bible_books'] as List<dynamic>? ?? [];
    final books = rawBooks.map((b) {
      if (b is Map<String, dynamic>) {
        return BibleBookOption.fromJson(b);
      }
      return BibleBookOption(value: b.toString(), label: b.toString());
    }).toList();

    return DailyVerseConfigModel(
      bibleVersions: (json['bible_versions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['RVR1960', 'NVI', 'DHH', 'TLA'],
      bibleBooks: books,
      maxLength: (json['max_length'] as num?)?.toInt() ?? 500,
      summaryMaxLength: (json['summary_max_length'] as num?)?.toInt() ?? 5000,
      videoRequired: json['video_required'] as bool? ?? false,
      videoMaxDurationSeconds:
          (json['video_max_duration_seconds'] as num?)?.toInt() ?? 180,
      videoMaxSizeMb: (json['video_max_size_mb'] as num?)?.toInt() ?? 150,
      videoAllowedFormats: (json['video_allowed_formats'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['mp4', 'mov', 'webm'],
      allowedColors: (json['allowed_colors'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      allowedFonts: (json['allowed_fonts'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['sans', 'serif', 'display', 'mono'],
      guidelines: json['guidelines'] as String?,
    );
  }
}

class DailyVerseMyAssignmentResponseModel extends DailyVerseMyAssignmentResponse {
  const DailyVerseMyAssignmentResponseModel({
    required super.hasAssignment,
    super.assignment,
    super.config,
  });

  factory DailyVerseMyAssignmentResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final hasAssignment = data['has_assignment'] as bool? ?? false;

    return DailyVerseMyAssignmentResponseModel(
      hasAssignment: hasAssignment,
      assignment: hasAssignment && data['assignment'] is Map<String, dynamic>
          ? DailyVerseMyAssignmentModel.fromJson(
              data['assignment'] as Map<String, dynamic>)
          : null,
      config: data['config'] is Map<String, dynamic>
          ? DailyVerseConfigModel.fromJson(data['config'] as Map<String, dynamic>)
          : null,
    );
  }
}
