import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/worship_assignment.dart';
import '../../providers/worship_next_service_provider.dart';
import '../worship/common/worship_badge.dart';
import '../worship/common/worship_date_block.dart';

/// "Tu próximo servicio": the nearest service, or nothing at all.
/// Expects a [WorshipNextServiceProvider] above it.
class HomeNextServiceCard extends StatelessWidget {
  final ValueChanged<WorshipAssignment> onOpen;
  const HomeNextServiceCard({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final a = context.watch<WorshipNextServiceProvider>().next;
    if (a == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final time = DateFormat.jm(locale).format(a.planStartsAt);
    final pending = a.isPending;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('Tu próximo servicio'),
                style: theme.textTheme.titleSmall,
              ),
              pending
                  ? WorshipBadge(context.tr('Por confirmar'))
                  : WorshipBadge(
                      context.tr('Confirmado'),
                      tone: WorshipTone.positive,
                    ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              WorshipDateBlock(a.planStartsAt),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.planTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${a.positionName} · $time',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => onOpen(a),
              child: Text(
                context.tr(pending ? 'Ver y confirmar' : 'Ver programación'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
