import 'chat_realtime.dart';
import 'daily_verse_engagement.dart';

class DailyVerseAppConfig {
  final int storyDurationSeconds;
  final bool videoAutoplay;
  final bool metricsEnabled;
  final String timezone;
  final DailyVerseEngagementConfig engagement;

  /// Where the WebSocket is, or null when the server has none.
  final ChatRealtimeConfig? realtime;

  const DailyVerseAppConfig({
    this.storyDurationSeconds = 8,
    this.videoAutoplay = true,
    this.metricsEnabled = true,
    this.timezone = 'America/Bogota',
    this.engagement = const DailyVerseEngagementConfig(),
    this.realtime,
  });
}

class DailyVerse {
  final int id;
  final String sourceType; // 'daily_verse' | 'fallback'
  final String? verseDate;
  final String verseText;
  final String referenceBook;
  final String? bookLabel;
  final int referenceChapter;
  final String referenceVerses;
  final String formattedReference;
  final String bibleVersion;
  final String? videoUrl;
  final String? thumbnailUrl;
  final int? videoDurationSeconds;
  final String themeBackgroundType; // 'solid' | 'gradient'
  final String themeBackgroundColor;
  final String? themeBackgroundGradientEnd;
  final String themeTextColor;
  final String themeFont; // 'sans' | 'serif' | 'display' | 'mono'
  final String themeAlignment; // 'left' | 'center' | 'right'
  final int? memberId;
  final String? memberName;
  final int? memberChurchId;
  final String? memberChurchName;
  final DateTime? publishedAt;
  final String? summaryHtml;

  const DailyVerse({
    required this.id,
    this.sourceType = 'daily_verse',
    this.verseDate,
    required this.verseText,
    required this.referenceBook,
    this.bookLabel,
    required this.referenceChapter,
    required this.referenceVerses,
    required this.formattedReference,
    required this.bibleVersion,
    this.videoUrl,
    this.thumbnailUrl,
    this.videoDurationSeconds,
    this.themeBackgroundType = 'gradient',
    this.themeBackgroundColor = '#1E3A8A',
    this.themeBackgroundGradientEnd,
    this.themeTextColor = '#FFFFFF',
    this.themeFont = 'sans',
    this.themeAlignment = 'center',
    this.memberId,
    this.memberName,
    this.memberChurchId,
    this.memberChurchName,
    this.publishedAt,
    this.summaryHtml,
  });

  /// Optional HTML summary, shown in the app as a third story.
  bool get hasSummary =>
      summaryHtml != null &&
      summaryHtml!.replaceAll(RegExp(r'<[^>]*>'), '').trim().isNotEmpty;

  bool get hasVideo => videoUrl != null && videoUrl!.trim().isNotEmpty;

  bool get isGradient =>
      themeBackgroundType == 'gradient' &&
      themeBackgroundGradientEnd != null &&
      themeBackgroundGradientEnd!.trim().isNotEmpty;

  bool get isFallback => sourceType == 'fallback';

  String get displayBook =>
      (bookLabel != null && bookLabel!.trim().isNotEmpty)
          ? bookLabel!
          : referenceBook;

  String get displayReference => formattedReference.trim().isNotEmpty
      ? '$formattedReference · $bibleVersion'
      : '$displayBook $referenceChapter:$referenceVerses · $bibleVersion';
}

class DailyVerseToday {
  final bool enabled;
  final String source; // 'scheduled' | 'last_published' | 'fallback_library' | 'opted_out' | 'none'
  final String date;
  final DailyVerseAppConfig appConfig;
  final DailyVerse? verse;
  final DailyVerseEngagementSummary? engagement;

  /// When this response came from the server; null for one built in memory.
  /// Decides how long it can be reused (see `DailyVerseFreshness`).
  final DateTime? fetchedAt;

  const DailyVerseToday({
    required this.enabled,
    required this.source,
    required this.date,
    this.appConfig = const DailyVerseAppConfig(),
    this.verse,
    this.engagement,
    this.fetchedAt,
  });

  DailyVerseToday copyWith({DailyVerseEngagementSummary? engagement}) {
    return DailyVerseToday(
      enabled: enabled,
      source: source,
      date: date,
      appConfig: appConfig,
      verse: verse,
      engagement: engagement ?? this.engagement,
      fetchedAt: fetchedAt,
    );
  }

  /// Reactions/comments only apply to published member verses, not fallbacks.
  bool get supportsEngagement =>
      verse != null && !verse!.isFallback && appConfig.engagement.anyEnabled;

  bool get isOptedOut => !enabled || source == 'opted_out';
  bool get hasVerse => enabled && verse != null;
  bool get isPlanB =>
      source == 'last_published' || source == 'fallback_library';
}

class RecordDailyVerseViewParams {
  final int verseId;
  final int storyIndex; // 1 verse | 2 video | 3 summary
  final String sourceType; // 'daily_verse' | 'fallback'
  final int? memberId;
  final String? documentNumber;
  final int? churchId;
  final String? viewerIdentifier;
  final int videoProgressPercent;
  final String? idempotencyKey;

  const RecordDailyVerseViewParams({
    required this.verseId,
    required this.storyIndex,
    this.sourceType = 'daily_verse',
    this.memberId,
    this.documentNumber,
    this.churchId,
    this.viewerIdentifier,
    this.videoProgressPercent = 0,
    this.idempotencyKey,
  });
}

