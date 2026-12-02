import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_plan_source.dart';

/// "Por programar": what has no plan yet in the next four weeks.
class WorshipPendingCard extends StatelessWidget {
  final List<WorshipPlanSource> pending;
  final VoidCallback onSchedule;

  const WorshipPendingCard({
    super.key,
    required this.pending,
    required this.onSchedule,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final soft = TextStyle(fontSize: 13, color: cs.onSurfaceVariant);
    final next = pending.isEmpty ? null : pending.first;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('Por programar'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(context.tr('Próximas 4 semanas'), style: soft),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${pending.length}',
                style: const TextStyle(
                  fontSize: 28,
                  height: 36 / 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: next == null
                    ? Text(context.tr('Todo está programado.'))
                    : Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  '${context.tr(pending.length == 1 ? 'servicio sin programar. El más cercano es el' : 'servicios sin programar. El más cercano es el')} ',
                            ),
                            TextSpan(
                              text: DateFormat(
                                'EEE d MMM',
                                locale,
                              ).format(next.startsAt).replaceAll('.', ''),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cs.primaryContainer,
                foregroundColor: cs.onPrimaryContainer,
              ),
              onPressed: onSchedule,
              child: Text(context.tr('Programar personas')),
            ),
          ),
        ],
      ),
    );
  }
}
