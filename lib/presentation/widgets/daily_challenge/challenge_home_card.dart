import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge_summary.dart';
import 'challenge_labels.dart';
import 'motion/challenge_pulse.dart';

/// Home card: today's open question, or a "done" message, plus the streak.
class ChallengeHomeCard extends StatelessWidget {
  final DailyChallengeToday today;
  final VoidCallback onOpen;
  final VoidCallback onAnswer;

  const ChallengeHomeCard({super.key, required this.today, required this.onOpen, required this.onAnswer});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final current = today.current;
    final streak = today.stats.currentStreak;
    final overline = current != null && current.total > 1
        ? '${context.tr('Reto de hoy')} · ${ChallengeLabels.questionOf(context, current.number, current.total)}'
        : context.tr('Reto de hoy');

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Icon(Icons.emoji_events_outlined, size: 18, color: cs.onSurface),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(overline.toUpperCase(),
                      style: TextStyle(fontSize: 12, letterSpacing: 0.6, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                ),
                if (streak > 0) ...[
                  ChallengePulse(child: Icon(Icons.local_fire_department_outlined, size: 16, color: cs.primary)),
                  Text(' $streak', style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary)),
                ],
              ]),
              const SizedBox(height: 10),
              Text(
                current?.question ?? context.tr('¡Completaste el reto de hoy! Vuelve mañana.'),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, height: 1.35, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              if (current != null)
                FilledButton(
                  onPressed: onAnswer,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: Text(context.tr('Responder ahora')),
                )
              else
                Text(
                  '${today.stats.totalPoints} ${context.tr('puntos')} · ${context.tr('Ver mis resultados')}',
                  style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
