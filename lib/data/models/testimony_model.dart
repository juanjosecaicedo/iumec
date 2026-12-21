import '../../domain/entities/testimony.dart';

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

class TestimonyModel extends Testimony {
  const TestimonyModel({
    required super.id,
    required super.churchId,
    super.memberId,
    required super.title,
    required super.content,
    super.category,
    super.isAnonymous,
    super.status,
    super.encouragementsCount,
    super.hasEncouraged,
    super.isOwner,
    super.authorName,
    super.churchName,
  });

  factory TestimonyModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final member = attrs['member'] is Map<String, dynamic>
        ? attrs['member'] as Map<String, dynamic>
        : null;
    return TestimonyModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      churchId: _toInt(attrs['church_id']) ?? 0,
      memberId: _toInt(attrs['member_id']),
      title: _toStr(attrs['title']) ?? '',
      content: _toStr(attrs['content']) ?? '',
      category: _toStr(attrs['category']) ?? 'other',
      isAnonymous: _toBool(attrs['is_anonymous'], false),
      status: _toStr(attrs['status']) ?? 'approved',
      encouragementsCount: _toInt(attrs['encouragements_count']) ?? 0,
      hasEncouraged: _toBool(attrs['has_encouraged'], false),
      isOwner: _toBool(attrs['is_owner'], false),
      authorName: _toStr(member?['full_name']),
      churchName: attrs['church'] is Map<String, dynamic>
          ? _toStr((attrs['church'] as Map<String, dynamic>)['name'])
          : null,
    );
  }
}
