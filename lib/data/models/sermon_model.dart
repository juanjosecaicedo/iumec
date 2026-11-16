import '../../domain/entities/sermon.dart';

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

class SermonSeriesModel extends SermonSeries {
  const SermonSeriesModel({
    required super.id,
    required super.churchId,
    required super.title,
    super.description,
    super.coverUrl,
    super.sermonsCount,
  });

  factory SermonSeriesModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    return SermonSeriesModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      churchId: _toInt(attrs['church_id']) ?? 0,
      title: _toStr(attrs['title']) ?? '',
      description: _toStr(attrs['description']),
      coverUrl: _toStr(attrs['cover_url']),
      sermonsCount: _toInt(attrs['sermons_count']) ?? 0,
    );
  }
}

class SermonModel extends Sermon {
  const SermonModel({
    required super.id,
    required super.churchId,
    super.sermonSeriesId,
    super.seriesTitle,
    required super.title,
    required super.speakerName,
    super.preachedAt,
    super.scriptureReference,
    super.description,
    super.videoUrl,
    super.audioUrl,
    super.studyGuideUrl,
    super.durationMinutes,
    super.viewsCount,
  });

  factory SermonModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final rawSeries = attrs['series'] is Map<String, dynamic>
        ? attrs['series'] as Map<String, dynamic>
        : null;
    final seriesData = rawSeries?['data'] is Map<String, dynamic>
        ? rawSeries!['data'] as Map<String, dynamic>
        : rawSeries;
    final seriesAttrs = seriesData?['attributes'] is Map<String, dynamic>
        ? seriesData!['attributes'] as Map<String, dynamic>
        : seriesData;

    return SermonModel(
      id: _toInt(json['id'] ?? attrs['id']) ?? 0,
      churchId: _toInt(attrs['church_id']) ?? 0,
      sermonSeriesId: _toInt(
        attrs['sermon_series_id'] ?? seriesData?['id'] ?? seriesAttrs?['id'],
      ),
      seriesTitle: _toStr(seriesAttrs?['title']),
      title: _toStr(attrs['title']) ?? '',
      speakerName: _toStr(attrs['speaker_name']) ?? '',
      preachedAt: _toStr(attrs['preached_at']),
      scriptureReference: _toStr(attrs['scripture_reference']),
      description: _toStr(attrs['description']),
      videoUrl: _toStr(attrs['video_url']),
      audioUrl: _toStr(attrs['audio_url']),
      studyGuideUrl: _toStr(attrs['study_guide_url']),
      durationMinutes: _toInt(attrs['duration_minutes']),
      viewsCount: _toInt(attrs['views_count']) ?? 0,
    );
  }
}

class SermonPageModel extends SermonPage {
  const SermonPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory SermonPageModel.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'] is List<dynamic>
        ? json['data'] as List<dynamic>
        : const <dynamic>[];
    final items = rawList
        .whereType<Map<String, dynamic>>()
        .map(SermonModel.fromJson)
        .toList();
    final meta = json['meta'] is Map<String, dynamic>
        ? json['meta'] as Map<String, dynamic>
        : null;
    return SermonPageModel(
      items: items,
      currentPage: _toInt(meta?['current_page']) ?? 1,
      lastPage: _toInt(meta?['last_page']) ?? 1,
      total: _toInt(meta?['total']) ?? items.length,
    );
  }
}
