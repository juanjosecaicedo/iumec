import 'package:material_ui/material_ui.dart';
import 'package:flutter_html/flutter_html.dart';
import '../../../../core/utils/url_launcher_util.dart';

/// Renders the (server-sanitized) summary HTML with a given text color.
class SummaryHtmlView extends StatelessWidget {
  final String html;
  final Color color;
  final double fontSize;

  const SummaryHtmlView({
    super.key,
    required this.html,
    required this.color,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final soft = color.withValues(alpha: 0.85);
    return Html(
      data: html,
      style: {
        'body': Style(
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
          color: color,
          fontSize: FontSize(fontSize),
          lineHeight: const LineHeight(1.55),
        ),
        'p': Style(margin: Margins.only(bottom: 12)),
        'h2': Style(fontSize: FontSize(fontSize + 6), fontWeight: FontWeight.w800, margin: Margins.only(bottom: 10)),
        'h3': Style(fontSize: FontSize(fontSize + 3), fontWeight: FontWeight.w700, margin: Margins.only(bottom: 8)),
        'h4': Style(fontSize: FontSize(fontSize + 1), fontWeight: FontWeight.w700, margin: Margins.only(bottom: 6)),
        'ul': Style(margin: Margins.only(bottom: 12)),
        'ol': Style(margin: Margins.only(bottom: 12)),
        'li': Style(margin: Margins.only(bottom: 6)),
        'blockquote': Style(
          margin: Margins.only(bottom: 12),
          padding: HtmlPaddings.only(left: 12),
          border: Border(left: BorderSide(color: soft, width: 3)),
          fontStyle: FontStyle.italic,
          color: soft,
        ),
        'a': Style(color: color, textDecoration: TextDecoration.underline),
      },
      onLinkTap: (url, _, _) {
        if (url != null) openExternalUrl(url);
      },
    );
  }
}
