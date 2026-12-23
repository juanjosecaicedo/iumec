import 'package:flutter_html/flutter_html.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../design_system.dart';

/// Content written in the panel's editor.
class NewsHtml extends StatelessWidget {
  final String html;
  const NewsHtml({super.key, required this.html});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Each weight is its own font: naming only the family fakes the bold.
    final bold = Style(
      fontWeight: FontWeight.w700,
      fontFamily: LuminaFaithDesignSystem.interText(16, weight: FontWeight.w700).fontFamily,
    );
    final heading = Style(
      fontWeight: FontWeight.w700,
      fontFamily: LuminaFaithDesignSystem.titleText(20).fontFamily,
      margin: Margins.only(top: 14, bottom: 8),
    );
    return Html(
      data: _unescape(html),
      style: {
        'body': Style(
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
          fontSize: FontSize(16),
          lineHeight: const LineHeight(1.6),
          color: cs.onSurface,
          letterSpacing: 0,
          fontFamily: LuminaFaithDesignSystem.interText(16).fontFamily,
        ),
        'strong': bold,
        'b': bold,
        'p': Style(margin: Margins.only(bottom: 12)),
        'h1': heading.copyWith(fontSize: FontSize(21)),
        'h2': heading.copyWith(fontSize: FontSize(19)),
        'h3': heading.copyWith(fontSize: FontSize(17)),
        'ul': Style(margin: Margins.only(bottom: 12, left: 16)),
        'ol': Style(margin: Margins.only(bottom: 12, left: 16)),
        'li': Style(margin: Margins.only(bottom: 6)),
        'blockquote': Style(
          margin: Margins.symmetric(vertical: 12),
          padding: HtmlPaddings.symmetric(horizontal: 14, vertical: 8),
          backgroundColor: cs.surfaceContainerLow,
        ),
        'a': Style(color: cs.primary, textDecoration: TextDecoration.underline),
      },
      onLinkTap: (url, _, _) {
        if (url != null) openExternalUrl(url);
      },
    );
  }

  /// Some old entries were saved with their tags escaped, even twice.
  static String _unescape(String raw) {
    final text = raw.contains('&amp;lt;') || raw.contains('&amp;gt;') ? raw.replaceAll('&amp;', '&') : raw;
    return text
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&nbsp;', ' ');
  }
}
