import '../../domain/entities/pray_queue.dart';
import '../../domain/entities/prayer_encouragement.dart';
import '../../domain/entities/prayer_request_update.dart';
import '../../domain/entities/prayer_wall_settings.dart';
import 'prayer_request_model.dart';

Map<String, dynamic> _attrs(Map<String, dynamic> json) =>
    json['attributes'] is Map<String, dynamic> ? json['attributes'] as Map<String, dynamic> : json;

int _int(dynamic raw, [int fallback = 0]) =>
    raw is num ? raw.toInt() : int.tryParse('${raw ?? ''}') ?? fallback;

bool _bool(dynamic raw, bool fallback) =>
    raw is bool ? raw : raw is num ? raw != 0 : fallback;

DateTime? _date(dynamic raw) => raw == null ? null : DateTime.tryParse(raw.toString());

class PrayerWallSettingsModel extends PrayerWallSettings {
  const PrayerWallSettingsModel({
    super.categories,
    super.encouragementsEnabled,
    super.encouragementsRequireReview,
    super.encouragementMaxLength,
    super.crossChurch,
  });

  factory PrayerWallSettingsModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;
    final rawCategories = (data['categories'] as List<dynamic>?) ?? const [];
    return PrayerWallSettingsModel(
      categories: rawCategories
          .whereType<Map<String, dynamic>>()
          .map((c) => PrayerCategory(value: '${c['value']}', label: '${c['label'] ?? c['value']}'))
          .toList(),
      encouragementsEnabled: _bool(data['encouragements_enabled'], true),
      encouragementsRequireReview: _bool(data['encouragements_require_review'], false),
      encouragementMaxLength: _int(data['encouragement_max_length'], 280),
      crossChurch: _bool(data['cross_church'], false),
    );
  }
}

class PrayerEncouragementModel extends PrayerEncouragement {
  const PrayerEncouragementModel({
    required super.id,
    required super.body,
    super.status,
    super.authorName,
    super.isMine,
    super.createdAt,
  });

  factory PrayerEncouragementModel.fromJson(Map<String, dynamic> json) {
    final a = _attrs(json);
    final member = a['member'] is Map<String, dynamic> ? a['member'] as Map<String, dynamic> : null;
    return PrayerEncouragementModel(
      id: _int(json['id'] ?? a['id']),
      body: '${a['body'] ?? ''}',
      status: '${a['status'] ?? 'published'}',
      authorName: member?['full_name']?.toString(),
      isMine: _bool(a['is_mine'], false),
      createdAt: _date(a['created_at']),
    );
  }
}

class PrayerRequestUpdateModel extends PrayerRequestUpdate {
  const PrayerRequestUpdateModel({required super.id, required super.body, super.createdAt});

  factory PrayerRequestUpdateModel.fromJson(Map<String, dynamic> json) {
    final a = _attrs(json);
    return PrayerRequestUpdateModel(
      id: _int(json['id'] ?? a['id']),
      body: '${a['body'] ?? ''}',
      createdAt: _date(a['created_at']),
    );
  }
}

class PrayQueueModel extends PrayQueue {
  const PrayQueueModel({super.items, super.total, super.urgent});

  factory PrayQueueModel.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] as Map<String, dynamic>? ?? const {};
    final items = ((json['data'] as List<dynamic>?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(PrayerRequestModel.fromJson)
        .toList();
    return PrayQueueModel(items: items, total: _int(meta['total'], items.length), urgent: _int(meta['urgent']));
  }
}
