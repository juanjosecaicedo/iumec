import '../../domain/entities/prayer_request_page.dart';
import 'prayer_request_model.dart';

class PrayerRequestPageModel extends PrayerRequestPage {
  const PrayerRequestPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory PrayerRequestPageModel.fromJson(Map<String, dynamic> json) {
    final rawList = (json['data'] as List<dynamic>?) ?? const [];
    final items = rawList
        .whereType<Map<String, dynamic>>()
        .map(PrayerRequestModel.fromJson)
        .toList();
    final meta = json['meta'] as Map<String, dynamic>?;
    return PrayerRequestPageModel(
      items: items,
      currentPage: (meta?['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta?['last_page'] as num?)?.toInt() ?? 1,
      total: (meta?['total'] as num?)?.toInt() ?? items.length,
    );
  }
}
