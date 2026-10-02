import '../../domain/entities/news_page.dart';
import 'news_model.dart';

class NewsPageModel extends NewsPage {
  const NewsPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory NewsPageModel.fromJson(Map<String, dynamic> json) {
    final dataList = json['data'] as List<dynamic>? ?? [];
    final meta = json['meta'] as Map<String, dynamic>? ?? {};
    final includedList = json['included'] as List<dynamic>? ?? [];

    final Map<String, dynamic> includedMap = {};
    for (final inc in includedList) {
      if (inc is Map<String, dynamic>) {
        final type = inc['type'] as String?;
        final id = inc['id']?.toString();
        if (type != null && id != null) {
          includedMap['${type}_$id'] = inc;
        }
      }
    }

    final items = dataList
        .map((e) => NewsModel.fromJson(e as Map<String, dynamic>, includedMap: includedMap))
        .toList();

    return NewsPageModel(
      items: items,
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      total: (meta['total'] as num?)?.toInt() ?? items.length,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': items.map((e) => (e as NewsModel).toJson()).toList(),
      'meta': {
        'current_page': currentPage,
        'last_page': lastPage,
        'total': total,
      },
    };
  }
}
