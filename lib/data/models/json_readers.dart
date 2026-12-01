/// Lenient readers for API values that may come as strings or numbers.
int? readInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.round();
  final s = v.toString();
  return int.tryParse(s) ?? double.tryParse(s)?.round();
}

double? readDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

String? readStr(dynamic v) {
  if (v == null) return null;
  if (v is String) return v;
  if (v is num || v is bool) return v.toString();
  return null;
}

bool readBool(dynamic v, [bool fallback = false]) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final lower = v.toString().toLowerCase();
  if (lower == 'true' || lower == '1') return true;
  if (lower == 'false' || lower == '0') return false;
  return fallback;
}

DateTime? readDate(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString().replaceFirst(' ', 'T'));

Map<String, dynamic>? readMap(dynamic v) => v is Map<String, dynamic> ? v : null;

List<Map<String, dynamic>> readList(dynamic v) =>
    v is List<dynamic> ? v.whereType<Map<String, dynamic>>().toList() : const [];
