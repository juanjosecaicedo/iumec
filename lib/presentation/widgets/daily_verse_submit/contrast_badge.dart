import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/daily_verse_contrast.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'field_issue_text.dart';

/// The text's contrast against the background, with the system's minimum.
/// Below it, the form warns or blocks, as configured.
class ContrastBadge extends StatelessWidget {
  const ContrastBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = context.watch<DailyVerseSubmitProvider>();
    final d = p.draft;
    final min = p.config.contrastMinRatio;
    final ratio = dailyVerseThemeContrast(
      textColor: d.textColor,
      backgroundColor: d.backgroundColor,
      gradient: d.gradient,
      gradientEnd: d.gradientEnd,
    );
    final ok = ratio != null && ratio >= min;
    final text = context.tr(ok ? 'Contraste {ratio}:1 (mínimo {min}:1)' : 'Contraste bajo: {ratio}:1 (mínimo {min}:1)')
        .replaceAll('{ratio}', ratio?.toStringAsFixed(1) ?? '-')
        .replaceAll('{min}', '$min');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: ok ? cs.primaryContainer : cs.errorContainer,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(ok ? Icons.check : Icons.warning_amber_rounded, size: 14, color: ok ? cs.onPrimaryContainer : cs.onErrorContainer),
          const SizedBox(width: 6),
          Flexible(
            child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ok ? cs.onPrimaryContainer : cs.onErrorContainer)),
          ),
        ]),
      ),
      FieldIssueText(issue: p.issues['theme_text_color']),
    ]);
  }
}
