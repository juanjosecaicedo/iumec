/// Small tolerant readers for the worship JSON (ids arrive as strings).
int? worshipInt(Object? v) =>
    v is int ? v : (v is num ? v.toInt() : int.tryParse('$v'));

String? worshipStr(Object? v) => v == null ? null : '$v';

bool worshipBool(Object? v, [bool fallback = false]) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) return v == '1' || v == 'true';
  return fallback;
}

/// The `attributes` of a JSON:API resource, with its `id` merged in.
Map<String, dynamic> worshipAttrs(Map<String, dynamic> json) {
  final data = json['data'] is Map<String, dynamic>
      ? json['data'] as Map<String, dynamic>
      : json;
  final attrs = data['attributes'] is Map<String, dynamic>
      ? data['attributes'] as Map<String, dynamic>
      : data;
  return {'id': data['id'], ...attrs};
}
