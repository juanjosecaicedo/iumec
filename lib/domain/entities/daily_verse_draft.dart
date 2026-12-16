import 'daily_verse.dart';
import 'daily_verse_video.dart';

/// What the member is writing for their daily verse, as the form holds it.
class DailyVerseDraft {
  final String verseText;
  final String book;
  final String chapter;
  final String verses;
  final String version;
  final DailyVerseUploadedVideo? video;

  /// The verse being edited already has a video on the server.
  final bool hasExistingVideo;
  final bool gradient;
  final String backgroundColor;
  final String? gradientEnd;
  final String textColor;
  final String font;
  final String alignment;
  final bool guidelinesConfirmed;

  const DailyVerseDraft({
    this.verseText = '',
    this.book = '',
    this.chapter = '1',
    this.verses = '',
    this.version = 'RVR1960',
    this.video,
    this.hasExistingVideo = false,
    this.gradient = false,
    this.backgroundColor = '#1E3A8A',
    this.gradientEnd,
    this.textColor = '#FFFFFF',
    this.font = 'sans',
    this.alignment = 'center',
    this.guidelinesConfirmed = false,
  });

  /// Starts from what the member already sent, when editing.
  factory DailyVerseDraft.fromVerse(DailyVerse v) => DailyVerseDraft(
        verseText: v.verseText,
        book: v.referenceBook,
        chapter: '${v.referenceChapter}',
        verses: v.referenceVerses,
        version: v.bibleVersion,
        hasExistingVideo: v.hasVideo,
        gradient: v.isGradient,
        backgroundColor: v.themeBackgroundColor,
        gradientEnd: v.themeBackgroundGradientEnd,
        textColor: v.themeTextColor,
        font: v.themeFont,
        alignment: v.themeAlignment,
      );

  bool get hasVideo => video != null || hasExistingVideo;

  /// Sets or clears the newly uploaded video, keeping the one on the server.
  DailyVerseDraft withVideo(DailyVerseUploadedVideo? value) => DailyVerseDraft(
        verseText: verseText, book: book, chapter: chapter, verses: verses, version: version,
        video: value, hasExistingVideo: hasExistingVideo, gradient: gradient,
        backgroundColor: backgroundColor, gradientEnd: gradientEnd, textColor: textColor,
        font: font, alignment: alignment, guidelinesConfirmed: guidelinesConfirmed,
      );

  DailyVerseDraft copyWith({
    String? verseText,
    String? book,
    String? chapter,
    String? verses,
    String? version,
    DailyVerseUploadedVideo? video,
    bool clearVideo = false,
    bool? gradient,
    String? backgroundColor,
    String? gradientEnd,
    String? textColor,
    String? font,
    String? alignment,
    bool? guidelinesConfirmed,
  }) {
    return DailyVerseDraft(
      verseText: verseText ?? this.verseText,
      book: book ?? this.book,
      chapter: chapter ?? this.chapter,
      verses: verses ?? this.verses,
      version: version ?? this.version,
      video: clearVideo ? null : video ?? this.video,
      hasExistingVideo: clearVideo ? false : hasExistingVideo,
      gradient: gradient ?? this.gradient,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      textColor: textColor ?? this.textColor,
      font: font ?? this.font,
      alignment: alignment ?? this.alignment,
      guidelinesConfirmed: guidelinesConfirmed ?? this.guidelinesConfirmed,
    );
  }

  /// The body the content endpoint expects. Without a new video the server
  /// keeps the one it has.
  Map<String, dynamic> toPayload({String? summaryHtml}) => {
        'verse_text': verseText.trim(),
        'reference_book': book,
        'reference_chapter': int.tryParse(chapter.trim()) ?? 0,
        'reference_verses': verses.trim(),
        'bible_version': version,
        ...?video?.toPayload(),
        'theme_background_type': gradient ? 'gradient' : 'solid',
        'theme_background_color': backgroundColor,
        'theme_background_gradient_end': gradient ? gradientEnd : null,
        'theme_text_color': textColor,
        'theme_font': font,
        'theme_alignment': alignment,
        'summary_html': summaryHtml,
        'guidelines_confirmed': guidelinesConfirmed,
      };
}
