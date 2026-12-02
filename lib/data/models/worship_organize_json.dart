/// Tolerant readers for the organizer JSON (ids arrive as strings).
Map<String, dynamic> organizeAttrs(Map<String, dynamic> json) =>
    json['attributes'] is Map<String, dynamic>
    ? json['attributes'] as Map<String, dynamic>
    : json;

int organizeInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.round();
  return int.tryParse('$v') ?? fallback;
}

int? organizeIntOrNull(dynamic v) =>
    v == null ? null : (v is num ? v.round() : int.tryParse('$v'));

List<Map<String, dynamic>> organizeItems(dynamic body) {
  final list = body is Map<String, dynamic> ? body['data'] : body;
  return list is List
      ? list.whereType<Map<String, dynamic>>().toList()
      : const [];
}
