import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/daily_verse_model.dart';

/// The last `GET daily-verses/today` response on this device, stored as the
/// server sent it, for one viewer context (church, member, document). Lets
/// the home show the verse at launch without calling the API or S3 again;
/// `DailyVerseFreshness` decides when it must be renewed.
@lazySingleton
class DailyVerseTodayCache {
  const DailyVerseTodayCache();

  static const _key = 'daily_verse_today_cache_v1';

  Future<DailyVerseTodayModel?> read(String context) async {
    try {
      final entry = await _readEntry();
      if (entry == null || entry['context'] != context) return null;
      final fetchedAt = DateTime.tryParse(entry['fetched_at'] as String? ?? '');
      final body = entry['body'];
      if (fetchedAt == null || body is! Map<String, dynamic>) return null;
      return DailyVerseTodayModel.fromJson(body, fetchedAt: fetchedAt);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(
    String context,
    Map<String, dynamic> body,
    DateTime fetchedAt,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'context': context,
          'fetched_at': fetchedAt.toUtc().toIso8601String(),
          'body': body,
        }),
      );
    } catch (_) {}
  }

  /// Replaces the stored counters (reactions, comments) of [context] with
  /// the ones the viewer just saw in the story, without renewing the entry.
  Future<void> updateEngagement(
    String context,
    Map<String, dynamic> engagement,
  ) async {
    try {
      final entry = await _readEntry();
      if (entry == null || entry['context'] != context) return;
      final body = entry['body'] as Map<String, dynamic>;
      final meta = Map<String, dynamic>.from(
        (body['meta'] as Map<String, dynamic>?) ?? const {},
      )..['engagement'] = engagement;
      body['meta'] = meta;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(entry));
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> _readEntry() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  }
}
