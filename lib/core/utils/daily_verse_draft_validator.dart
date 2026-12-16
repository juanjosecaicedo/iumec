import '../../domain/entities/daily_verse_draft.dart';
import '../../domain/entities/daily_verse_my_assignment.dart';
import 'daily_verse_contrast.dart';
import 'summary_markup.dart';

/// A form error: a translatable message and the values it mentions, such as
/// `{max}`. Messages from the server come already translated, with no values.
class DailyVerseIssue {
  final String message;
  final Map<String, String> params;

  const DailyVerseIssue(this.message, [this.params = const {}]);
}

/// The three steps of the form and the fields each one shows.
abstract final class DailyVerseFormSteps {
  static const verse = 0;
  static const design = 1;
  static const send = 2;

  static int of(String field) {
    if (field.startsWith('theme_')) return design;
    if (field == 'summary_html' || field == 'guidelines_confirmed') return send;
    return verse;
  }

  /// The first step that holds one of [fields].
  static int first(Iterable<String> fields) =>
      fields.map(of).fold(send, (a, b) => a < b ? a : b);
}

/// The web form's rules (`validateContentForm`), with the system settings.
Map<String, DailyVerseIssue> validateDailyVerseDraft(
  DailyVerseDraft d,
  DailyVerseConfig config, {
  String summaryMarkup = '',
}) {
  final issues = <String, DailyVerseIssue>{};
  final text = d.verseText.trim();
  if (text.length < 3) {
    issues['verse_text'] = const DailyVerseIssue('Ingresa el texto del versículo.');
  } else if (d.verseText.length > config.maxLength) {
    issues['verse_text'] = DailyVerseIssue(
      'El versículo supera el máximo de {max} caracteres.',
      {'max': '${config.maxLength}'},
    );
  }
  if (d.book.trim().isEmpty) {
    issues['reference_book'] = const DailyVerseIssue('Elige el libro bíblico.');
  }
  final chapter = int.tryParse(d.chapter.trim());
  if (chapter == null || chapter < 1) {
    issues['reference_chapter'] = const DailyVerseIssue('Ingresa un capítulo válido.');
  }
  if (d.verses.trim().isEmpty) {
    issues['reference_verses'] = const DailyVerseIssue('Indica los versículos');
  }
  if (d.version.isEmpty) {
    issues['bible_version'] = const DailyVerseIssue('Selecciona una versión de la Biblia.');
  }
  if (config.videoRequired && !d.hasVideo) {
    issues['video_path'] = const DailyVerseIssue('Debes subir un video corto.');
  }
  final ratio = dailyVerseThemeContrast(
    textColor: d.textColor,
    backgroundColor: d.backgroundColor,
    gradient: d.gradient,
    gradientEnd: d.gradientEnd,
  );
  if (config.blocksLowContrast && (ratio == null || ratio < config.contrastMinRatio)) {
    issues['theme_text_color'] = DailyVerseIssue(
      'El contraste ({ratio}:1) es inferior al mínimo exigido ({min}:1).',
      {'ratio': ratio?.toStringAsFixed(2) ?? '-', 'min': '${config.contrastMinRatio}'},
    );
  }
  if (summaryPlainLength(summaryMarkupToHtml(summaryMarkup)) > config.summaryMaxLength) {
    issues['summary_html'] = DailyVerseIssue(
      'El resumen no puede superar {max} caracteres.',
      {'max': '${config.summaryMaxLength}'},
    );
  }
  if (!d.guidelinesConfirmed) {
    issues['guidelines_confirmed'] = const DailyVerseIssue('Debes confirmar que leíste y cumples las pautas.');
  }
  return issues;
}

/// Plain-text length of the reflection's HTML, as the server counts it.
int summaryPlainLength(String? html) {
  if (html == null) return 0;
  return html
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll(RegExp(r'&[a-z#0-9]+;', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .length;
}
