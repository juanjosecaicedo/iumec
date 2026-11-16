class SermonSeries {
  final int id;
  final int churchId;
  final String title;
  final String? description;
  final String? coverUrl;
  final int sermonsCount;

  const SermonSeries({
    required this.id,
    required this.churchId,
    required this.title,
    this.description,
    this.coverUrl,
    this.sermonsCount = 0,
  });
}

class Sermon {
  final int id;
  final int churchId;
  final int? sermonSeriesId;
  final String? seriesTitle;
  final String title;
  final String speakerName;
  final String? preachedAt;
  final String? scriptureReference;
  final String? description;
  final String? videoUrl;
  final String? audioUrl;
  final String? studyGuideUrl;
  final int? durationMinutes;
  final int viewsCount;

  const Sermon({
    required this.id,
    required this.churchId,
    this.sermonSeriesId,
    this.seriesTitle,
    required this.title,
    required this.speakerName,
    this.preachedAt,
    this.scriptureReference,
    this.description,
    this.videoUrl,
    this.audioUrl,
    this.studyGuideUrl,
    this.durationMinutes,
    this.viewsCount = 0,
  });
}

class SermonPage {
  final List<Sermon> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const SermonPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}
