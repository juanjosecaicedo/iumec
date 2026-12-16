import '../../domain/entities/daily_verse_color_preset.dart';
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
    super.memberName,
    super.churchName,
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
      memberName: json['member_name'] as String?,
      churchName: json['church_name'] as String?,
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
    super.colorPresets,
    super.allowedFonts,
    super.contrastMinRatio,
    super.contrastEnforcement,
    super.allowEditAfterSubmit,
    super.requireApproval,
    super.publishTime,
    super.guidelines,
  });

  static List<String> _strings(dynamic raw, List<String> fallback) =>
      raw is List ? raw.map((e) => e.toString()).toList() : fallback;

  static bool _bool(dynamic raw, bool fallback) => switch (raw) {
        bool b => b,
        num n => n != 0,
        String s => s == 'true' || s == '1',
        _ => fallback,
      };

  /// Palettes come as objects; an old server may send bare hex strings.
  static List<DailyVerseColorPreset> _presets(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final p in raw)
        if (p is Map<String, dynamic>)
          DailyVerseColorPreset(
            name: p['name']?.toString() ?? '',
            background: p['background']?.toString() ?? '#1E3A8A',
            gradientEnd: p['gradient_end']?.toString(),
            text: p['text']?.toString() ?? '#FFFFFF',
          )
        else if (p is String)
          DailyVerseColorPreset(name: p, background: p, text: '#FFFFFF'),
    ];
  }

  /// Guidelines are a list of lines; a single text is split by lines.
  static List<String> _guidelines(dynamic raw) {
    if (raw is List) return raw.map((e) => e.toString()).where((e) => e.trim().isNotEmpty).toList();
    if (raw is String) return raw.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return const [];
  }

  factory DailyVerseConfigModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DailyVerseConfigModel();

    final rawBooks = json['bible_books'] as List<dynamic>? ?? [];
    final books = rawBooks.map((b) {
      if (b is Map<String, dynamic>) return BibleBookOption.fromJson(b);
      return BibleBookOption(value: b.toString(), label: b.toString());
    }).toList();

    return DailyVerseConfigModel(
      bibleVersions: _strings(json['bible_versions'], const ['RVR1960', 'NVI', 'DHH', 'TLA']),
      bibleBooks: books,
      maxLength: (json['max_length'] as num?)?.toInt() ?? 500,
      summaryMaxLength: (json['summary_max_length'] as num?)?.toInt() ?? 5000,
      videoRequired: _bool(json['video_required'], false),
      videoMaxDurationSeconds: (json['video_max_duration_seconds'] as num?)?.toInt() ?? 180,
      videoMaxSizeMb: (json['video_max_size_mb'] as num?)?.toInt() ?? 150,
      videoAllowedFormats: _strings(json['video_allowed_formats'], const ['mp4', 'mov', 'webm']),
      colorPresets: _presets(json['allowed_colors']),
      allowedFonts: _strings(json['allowed_fonts'], const ['sans', 'serif', 'display', 'mono']),
      contrastMinRatio: double.tryParse('${json['contrast_min_ratio'] ?? ''}') ?? 4.5,
      contrastEnforcement: json['contrast_enforcement']?.toString() ?? 'warn',
      allowEditAfterSubmit: _bool(json['allow_edit_after_submit'], true),
      requireApproval: _bool(json['require_approval'], true),
      publishTime: json['publish_time']?.toString(),
      guidelines: _guidelines(json['guidelines']),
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
          ? DailyVerseMyAssignmentModel.fromJson(data['assignment'] as Map<String, dynamic>)
          : null,
      config: data['config'] is Map<String, dynamic>
          ? DailyVerseConfigModel.fromJson(data['config'] as Map<String, dynamic>)
          : null,
    );
  }
}
