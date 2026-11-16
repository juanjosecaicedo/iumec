import '../../domain/entities/reading_plan.dart';

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.round();
  final s = v.toString();
  return int.tryParse(s) ?? double.tryParse(s)?.round();
}

String? _toStr(dynamic v) {
  if (v == null) return null;
  if (v is String) return v;
  if (v is num || v is bool) return v.toString();
  return null;
}

bool _toBool(dynamic v, [bool fallback = false]) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final lower = v.toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
  }
  return fallback;
}

List<dynamic> _toList(dynamic v) {
  if (v is List<dynamic>) return v;
  if (v is Map<String, dynamic> && v['data'] is List<dynamic>) {
    return v['data'] as List<dynamic>;
  }
  return const <dynamic>[];
}

DateTime? _toDate(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString().replaceFirst(' ', 'T'));

class ReadingPlanDayModel extends ReadingPlanDay {
  const ReadingPlanDayModel({
    required super.id,
    required super.readingPlanId,
    required super.dayNumber,
    required super.title,
    required super.scriptureReference,
    required super.devotionalContent,
    super.reflectionQuestion,
  });

  factory ReadingPlanDayModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    return ReadingPlanDayModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      readingPlanId: _toInt(attrs['reading_plan_id']) ?? 0,
      dayNumber: _toInt(attrs['day_number']) ?? 1,
      title: _toStr(attrs['title']) ?? '',
      scriptureReference: _toStr(attrs['scripture_reference']) ?? '',
      devotionalContent: _toStr(attrs['devotional_content']) ?? '',
      reflectionQuestion: _toStr(attrs['reflection_question']),
    );
  }
}

class ReadingPlanModel extends ReadingPlan {
  const ReadingPlanModel({
    required super.id,
    super.churchId,
    super.isGlobal,
    required super.title,
    super.description,
    required super.durationDays,
    required super.category,
    super.isPublished,
    super.daysCount,
    super.isEnrolled,
    super.currentDay,
    super.streakDays,
    super.completedDaysCount,
    super.progressPercentage,
    super.completedAt,
    super.completedDayIds,
    super.notesByDay,
    super.days,
  });

  factory ReadingPlanModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final rawCompleted = _toList(attrs['completed_day_ids']);
    final rawNotes = attrs['notes_by_day'] is Map<String, dynamic>
        ? attrs['notes_by_day'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawDays = _toList(attrs['days']);

    return ReadingPlanModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      churchId: _toInt(attrs['church_id']),
      isGlobal: _toBool(attrs['is_global'], false),
      title: _toStr(attrs['title']) ?? '',
      description: _toStr(attrs['description']),
      durationDays: _toInt(attrs['duration_days']) ?? 1,
      category: _toStr(attrs['category']) ?? 'devotional',
      isPublished: _toBool(attrs['is_published'], true),
      daysCount: _toInt(attrs['days_count']) ?? rawDays.length,
      isEnrolled: _toBool(attrs['is_enrolled'], false),
      currentDay: _toInt(attrs['current_day']) ?? 1,
      streakDays: _toInt(attrs['streak_days']) ?? 0,
      completedDaysCount: _toInt(attrs['completed_days_count']) ?? 0,
      progressPercentage: _toInt(attrs['progress_percentage']) ?? 0,
      completedAt: _toDate(attrs['completed_at']),
      completedDayIds: rawCompleted.map((e) => _toInt(e) ?? 0).toList(),
      notesByDay: rawNotes.map((k, v) => MapEntry(k, v.toString())),
      days: rawDays
          .whereType<Map<String, dynamic>>()
          .map(ReadingPlanDayModel.fromJson)
          .toList(),
    );
  }
}

class ReadingPlanPageModel extends ReadingPlanPage {
  const ReadingPlanPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory ReadingPlanPageModel.fromJson(Map<String, dynamic> json) {
    final rawList = _toList(json['data']);
    final items = rawList
        .whereType<Map<String, dynamic>>()
        .map(ReadingPlanModel.fromJson)
        .toList();
    final meta = json['meta'] is Map<String, dynamic>
        ? json['meta'] as Map<String, dynamic>
        : null;
    return ReadingPlanPageModel(
      items: items,
      currentPage: _toInt(meta?['current_page']) ?? 1,
      lastPage: _toInt(meta?['last_page']) ?? 1,
      total: _toInt(meta?['total']) ?? items.length,
    );
  }
}
