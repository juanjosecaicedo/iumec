import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';

const submitStepNames = ['Versículo', 'Diseño', 'Enviar'];

/// Three bars with their names; a step already passed can be tapped.
class SubmitStepsIndicator extends StatelessWidget {
  const SubmitStepsIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = context.watch<DailyVerseSubmitProvider>();
    return Row(children: [
      for (var i = 0; i < submitStepNames.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            button: i < p.step,
            selected: i == p.step,
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: i < p.step ? () => p.goTo(i) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(height: 4, decoration: BoxDecoration(
                    color: i <= p.step ? cs.primary : cs.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  )),
                  const SizedBox(height: 6),
                  Text(
                    '${i + 1} · ${context.tr(submitStepNames[i])}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: i == p.step ? FontWeight.w600 : FontWeight.w400,
                      color: i == p.step ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ],
    ]);
  }
}
