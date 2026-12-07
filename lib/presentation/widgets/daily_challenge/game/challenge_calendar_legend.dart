import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'challenge_dashed_ring.dart';

/// What each kind of day in the calendar means.
class ChallengeCalendarLegend extends StatelessWidget {
  const ChallengeCalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        _item(context, context.tr('Respondido'),
            _swatch(BoxDecoration(color: cs.primaryContainer, shape: BoxShape.circle, border: Border.all(color: cs.primary)))),
        _item(context, context.tr('Protegido'), ChallengeDashedRing(color: cs.onSurfaceVariant, child: _swatch(null))),
        _item(context, context.tr('Sin pregunta'), _swatch(BoxDecoration(color: cs.surfaceContainer, shape: BoxShape.circle))),
      ],
    );
  }

  Widget _swatch(BoxDecoration? decoration) => Container(width: 12, height: 12, decoration: decoration);

  Widget _item(BuildContext context, String text, Widget swatch) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          swatch,
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      );
}
