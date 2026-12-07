/// Lenient readers for the daily challenge game JSON.
int? jInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.round();
  return int.tryParse(v.toString());
}

double jDouble(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? 0;
}

String? jStr(dynamic v) => v == null ? null : v.toString();

bool jBool(dynamic v, [bool fallback = false]) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) return v == 'true' || v == '1';
  return fallback;
}

Map<String, dynamic> jMap(dynamic v) =>
    v is Map<String, dynamic> ? v : const <String, dynamic>{};

List<Map<String, dynamic>> jMaps(dynamic v) =>
    v is List ? v.whereType<Map<String, dynamic>>().toList() : const [];

DateTime? jDateOrNull(dynamic v) => DateTime.tryParse(v?.toString() ?? '');

DateTime jDate(dynamic v) => jDateOrNull(v) ?? DateTime.now();
