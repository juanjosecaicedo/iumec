import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/app_config_model.dart';

@lazySingleton
class AppConfigLocalDataSource {
  const AppConfigLocalDataSource();

  static const _dataKey = 'app_config_cache';
  static const _cachedAtKey = 'app_config_cache_timestamp';
  static const cacheTtl = Duration(hours: 1);

  Future<AppConfigModel?> readCached() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedAtMillis = prefs.getInt(_cachedAtKey);
    final rawData = prefs.getString(_dataKey);
    if (cachedAtMillis == null || rawData == null) return null;

    final cachedAt = DateTime.fromMillisecondsSinceEpoch(cachedAtMillis);
    if (DateTime.now().difference(cachedAt) > cacheTtl) return null;

    return AppConfigModel.fromJson(jsonDecode(rawData) as Map<String, dynamic>);
  }

  Future<void> save(AppConfigModel config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dataKey, jsonEncode(config.toJson()));
    await prefs.setInt(_cachedAtKey, DateTime.now().millisecondsSinceEpoch);
  }
}
