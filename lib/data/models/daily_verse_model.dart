import '../../domain/entities/daily_verse.dart';
import 'daily_verse_engagement_model.dart';
import 'realtime_config_model.dart';

class DailyVerseAppConfigModel extends DailyVerseAppConfig {
  const DailyVerseAppConfigModel({
    super.storyDurationSeconds,
    super.videoAutoplay,
    super.metricsEnabled,
    super.timezone,
    super.engagement,
    super.realtime,
  });

  factory DailyVerseAppConfigModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DailyVerseAppConfigModel();
    return DailyVerseAppConfigModel(
      storyDurationSeconds:
          (json['story_duration_seconds'] as num?)?.toInt() ?? 8,
      videoAutoplay: json['video_autoplay'] as bool? ?? true,
      metricsEnabled: json['metrics_enabled'] as bool? ?? true,
      timezone: json['timezone'] as String? ?? 'America/Bogota',
      engagement: DailyVerseEngagementConfigModel.fromJson(
        json['engagement'] as Map<String, dynamic>?,
      ),
      realtime: RealtimeConfigModel.tryParse(json['realtime']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'story_duration_seconds': storyDurationSeconds,
      'video_autoplay': videoAutoplay,
      'metrics_enabled': metricsEnabled,
      'timezone': timezone,
      'engagement': DailyVerseEngagementConfigModel.toJson(engagement),
      'realtime': RealtimeConfigModel.toJson(realtime),
    };
  }
}

class DailyVerseModel extends DailyVerse {
  const DailyVerseModel({
    required super.id,
    super.sourceType,
    super.verseDate,
    required super.verseText,
    required super.referenceBook,
    super.bookLabel,
    required super.referenceChapter,
    required super.referenceVerses,
    required super.formattedReference,
    required super.bibleVersion,
    super.videoUrl,
    super.thumbnailUrl,
    super.videoDurationSeconds,
    super.themeBackgroundType,
    super.themeBackgroundColor,
    super.themeBackgroundGradientEnd,
    super.themeTextColor,
    super.themeFont,
    super.themeAlignment,
    super.memberId,
    super.memberName,
    super.memberChurchId,
    super.memberChurchName,
    super.publishedAt,
    super.summaryHtml,
  });

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    final str = raw.toString().trim();
    if (str.isEmpty) return null;
    return DateTime.tryParse(str.replaceFirst(' ', 'T'));
  }

  factory DailyVerseModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;

    final bookData = attrs['book'];
    String? resolvedBookLabel;
    String resolvedReferenceBook = attrs['reference_book'] as String? ?? '';

    if (bookData is Map<String, dynamic>) {
      resolvedBookLabel = bookData['label'] as String?;
      final bookVal = bookData['value'] as String?;
      if (resolvedReferenceBook.isEmpty && bookVal != null) {
        resolvedReferenceBook = bookVal;
      }
    }

    return DailyVerseModel(
      id:
          int.tryParse(json['id']?.toString() ?? '') ??
          (attrs['id'] as num?)?.toInt() ??
          0,
      sourceType: attrs['source_type'] as String? ?? 'daily_verse',
      verseDate: attrs['verse_date'] as String?,
      verseText: attrs['verse_text'] as String? ?? '',
      referenceBook: resolvedReferenceBook,
      bookLabel: resolvedBookLabel,
      referenceChapter: (attrs['reference_chapter'] as num?)?.toInt() ?? 1,
      referenceVerses: attrs['reference_verses']?.toString() ?? '',
      formattedReference: attrs['formatted_reference'] as String? ?? '',
      bibleVersion: attrs['bible_version'] as String? ?? '',
      videoUrl: attrs['video_url'] as String?,
      thumbnailUrl: attrs['thumbnail_url'] as String?,
      videoDurationSeconds:
          (attrs['video_duration_seconds'] as num?)?.toInt(),
      themeBackgroundType:
          attrs['theme_background_type'] as String? ?? 'gradient',
      themeBackgroundColor:
          attrs['theme_background_color'] as String? ?? '#1E3A8A',
      themeBackgroundGradientEnd:
          attrs['theme_background_gradient_end'] as String?,
      themeTextColor: attrs['theme_text_color'] as String? ?? '#FFFFFF',
      themeFont: attrs['theme_font'] as String? ?? 'sans',
      themeAlignment: attrs['theme_alignment'] as String? ?? 'center',
      memberId: (attrs['member_id'] as num?)?.toInt(),
      memberName: attrs['member_name'] as String?,
      memberChurchId: (attrs['member_church_id'] as num?)?.toInt(),
      memberChurchName: attrs['member_church_name'] as String?,
      publishedAt: _parseDate(attrs['published_at']),
      summaryHtml: attrs['summary_html'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id.toString(),
      'type': sourceType == 'fallback'
          ? 'daily_verse_fallback_verses'
          : 'daily_verses',
      'attributes': {
        'source_type': sourceType,
        'verse_date': verseDate,
        'verse_text': verseText,
        'reference_book': referenceBook,
        if (bookLabel != null) 'book': {'value': referenceBook, 'label': bookLabel},
        'reference_chapter': referenceChapter,
        'reference_verses': referenceVerses,
        'formatted_reference': formattedReference,
        'bible_version': bibleVersion,
        'video_url': videoUrl,
        'thumbnail_url': thumbnailUrl,
        'video_duration_seconds': videoDurationSeconds,
        'theme_background_type': themeBackgroundType,
        'theme_background_color': themeBackgroundColor,
        'theme_background_gradient_end': themeBackgroundGradientEnd,
        'theme_text_color': themeTextColor,
        'theme_font': themeFont,
        'theme_alignment': themeAlignment,
        'member_id': memberId,
        'member_name': memberName,
        'member_church_id': memberChurchId,
        'member_church_name': memberChurchName,
        'published_at': publishedAt?.toIso8601String(),
        'summary_html': summaryHtml,
      },
    };
  }
}

class DailyVerseTodayModel extends DailyVerseToday {
  const DailyVerseTodayModel({
    required super.enabled,
    required super.source,
    required super.date,
    super.appConfig,
    super.verse,
    super.engagement,
    super.fetchedAt,
  });

  factory DailyVerseTodayModel.fromJson(
    Map<String, dynamic> json, {
    DateTime? fetchedAt,
  }) {
    final meta = (json['meta'] as Map<String, dynamic>?) ?? const {};
    final rawData = json['data'];

    DailyVerseModel? verseModel;
    if (rawData is Map<String, dynamic>) {
      verseModel = DailyVerseModel.fromJson(rawData);
    }

    return DailyVerseTodayModel(
      enabled: meta['enabled'] as bool? ?? true,
      source: meta['source'] as String? ?? (verseModel != null ? 'scheduled' : 'none'),
      date: meta['date'] as String? ?? '',
      appConfig: DailyVerseAppConfigModel.fromJson(
        meta['app_config'] as Map<String, dynamic>?,
      ),
      verse: verseModel,
      engagement: meta['engagement'] is Map<String, dynamic>
          ? DailyVerseEngagementSummaryModel.fromJson(
              meta['engagement'] as Map<String, dynamic>,
            )
          : null,
      fetchedAt: fetchedAt,
    );
  }

  Map<String, dynamic> toJson() {
    final config = appConfig is DailyVerseAppConfigModel
        ? (appConfig as DailyVerseAppConfigModel).toJson()
        : DailyVerseAppConfigModel(
            storyDurationSeconds: appConfig.storyDurationSeconds,
            videoAutoplay: appConfig.videoAutoplay,
            metricsEnabled: appConfig.metricsEnabled,
            timezone: appConfig.timezone,
            engagement: appConfig.engagement,
            realtime: appConfig.realtime,
          ).toJson();

    final verseJson = verse is DailyVerseModel
        ? (verse as DailyVerseModel).toJson()
        : (verse != null
            ? DailyVerseModel(
                id: verse!.id,
                sourceType: verse!.sourceType,
                verseDate: verse!.verseDate,
                verseText: verse!.verseText,
                referenceBook: verse!.referenceBook,
                bookLabel: verse!.bookLabel,
                referenceChapter: verse!.referenceChapter,
                referenceVerses: verse!.referenceVerses,
                formattedReference: verse!.formattedReference,
                bibleVersion: verse!.bibleVersion,
                videoUrl: verse!.videoUrl,
                thumbnailUrl: verse!.thumbnailUrl,
                videoDurationSeconds: verse!.videoDurationSeconds,
                themeBackgroundType: verse!.themeBackgroundType,
                themeBackgroundColor: verse!.themeBackgroundColor,
                themeBackgroundGradientEnd: verse!.themeBackgroundGradientEnd,
                themeTextColor: verse!.themeTextColor,
                themeFont: verse!.themeFont,
                themeAlignment: verse!.themeAlignment,
                memberId: verse!.memberId,
                memberName: verse!.memberName,
                memberChurchId: verse!.memberChurchId,
                memberChurchName: verse!.memberChurchName,
                publishedAt: verse!.publishedAt,
                summaryHtml: verse!.summaryHtml,
              ).toJson()
            : null);

    return {
      'data': verseJson,
      'meta': {
        'enabled': enabled,
        'source': source,
        'date': date,
        'app_config': config,
      },
    };
  }
}

