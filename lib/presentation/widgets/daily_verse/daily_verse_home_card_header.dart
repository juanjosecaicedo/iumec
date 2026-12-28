import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_verse.dart';

/// "Versículo del día" and, across from it, the reference.
class DailyVerseHomeCardHeader extends StatelessWidget {
  final DailyVerseToday state;
  final DailyVerse verse;

  const DailyVerseHomeCardHeader({super.key, required this.state, required this.verse});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        children: [
          Text(
            context.tr(state.isPlanB ? 'Versículo destacado' : 'Versículo del día'),
            style: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600),
          ),
          Text(verse.displayReference, style: LuminaFaithDesignSystem.interText(14, color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}
