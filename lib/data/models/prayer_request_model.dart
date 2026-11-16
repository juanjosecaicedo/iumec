import '../../domain/entities/prayer_request.dart';

class PrayerRequestModel extends PrayerRequest {
  const PrayerRequestModel({
    required super.id,
    required super.churchId,
    super.memberId,
    required super.title,
    required super.description,
    required super.visibility,
    required super.visibilityLabel,
    required super.status,
    required super.statusLabel,
    super.answeredAt,
    super.answeredNote,
    super.prayersCount,
    super.isModerated,
    super.hasPrayed,
    super.isOwner,
    super.authorName,
    super.churchName,
    super.createdAt,
    super.updatedAt,
  });

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString().replaceFirst(' ', 'T'));
  }

  static int? _parseInt(dynamic raw) {
    if (raw == null) return null;
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    final s = raw.toString();
    return int.tryParse(s) ?? double.tryParse(s)?.round();
  }

  static String? _toStr(dynamic v) {
    if (v == null) return null;
    if (v is String) return v;
    if (v is num || v is bool) return v.toString();
    return null;
  }

  static bool _toBool(dynamic v, [bool fallback = false]) {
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

  static String? _extractAuthorName(Map<String, dynamic> attrs) {
    final rawMember = attrs['member'];
    if (rawMember is! Map<String, dynamic>) return null;
    final data = rawMember['data'] is Map<String, dynamic>
        ? rawMember['data'] as Map<String, dynamic>
        : rawMember;
    final memberAttrs = data['attributes'] is Map<String, dynamic>
        ? data['attributes'] as Map<String, dynamic>
        : data;
    final full = _toStr(memberAttrs['full_name']);
    if (full != null && full.trim().isNotEmpty) return full.trim();
    final combined =
        '${_toStr(memberAttrs['first_name']) ?? ''} ${_toStr(memberAttrs['last_name']) ?? ''}'
            .trim();
    return combined.isEmpty ? null : combined;
  }

  static String? _extractChurchName(Map<String, dynamic> attrs) {
    final rawChurch = attrs['church'];
    if (rawChurch is! Map<String, dynamic>) return null;
    final data = rawChurch['data'] is Map<String, dynamic>
        ? rawChurch['data'] as Map<String, dynamic>
        : rawChurch;
    final churchAttrs = data['attributes'] is Map<String, dynamic>
        ? data['attributes'] as Map<String, dynamic>
        : data;
    return _toStr(churchAttrs['name']);
  }

  factory PrayerRequestModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final id = _parseInt(json['id'] ?? attrs['id']) ?? 0;

    return PrayerRequestModel(
      id: id,
      churchId: _parseInt(attrs['church_id']) ?? 0,
      memberId: _parseInt(attrs['member_id']),
      title: _toStr(attrs['title']) ?? '',
      description: _toStr(attrs['description']) ?? '',
      visibility: _toStr(attrs['visibility']) ?? 'public',
      visibilityLabel: _toStr(attrs['visibility_label']) ?? '',
      status: _toStr(attrs['status']) ?? 'active',
      statusLabel: _toStr(attrs['status_label']) ?? '',
      answeredAt: _parseDate(attrs['answered_at']),
      answeredNote: _toStr(attrs['answered_note']),
      prayersCount: _parseInt(attrs['prayers_count']) ?? 0,
      isModerated: _toBool(attrs['is_moderated'], false),
      hasPrayed: _toBool(attrs['has_prayed'], false),
      isOwner: _toBool(attrs['is_owner'], false),
      authorName: _extractAuthorName(attrs),
      churchName: _extractChurchName(attrs),
      createdAt: _parseDate(attrs['created_at']),
      updatedAt: _parseDate(attrs['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': 'prayer-requests',
        'attributes': {
          'church_id': churchId,
          'member_id': memberId,
          'title': title,
          'description': description,
          'visibility': visibility,
          'visibility_label': visibilityLabel,
          'status': status,
          'status_label': statusLabel,
          'answered_at': answeredAt?.toIso8601String(),
          'answered_note': answeredNote,
          'prayers_count': prayersCount,
          'is_moderated': isModerated,
          'has_prayed': hasPrayed,
          'is_owner': isOwner,
          'created_at': createdAt?.toIso8601String(),
          'updated_at': updatedAt?.toIso8601String(),
        },
      };
}
