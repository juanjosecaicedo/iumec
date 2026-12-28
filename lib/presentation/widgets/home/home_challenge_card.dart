import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../daily_challenge/challenge_labels.dart';

/// Today's question, waiting for the member's answer.
class HomeChallengeCard extends StatelessWidget {
  final DailyChallengeQuestion question;
  final Widget? streak;
  final VoidCallback onOpen;
  final VoidCallback onAnswer;

  const HomeChallengeCard({
    super.key,
    required this.question,
    required this.onOpen,
    required this.onAnswer,
    this.streak,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final title = question.total > 1
        ? '${context.tr('Reto de hoy')} · ${ChallengeLabels.questionOf(context, question.number, question.total)}'
        : context.tr('Reto de hoy');
    return Material(
      color: cs.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.emoji_events_outlined, size: 24, color: cs.onSurface),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(title, style: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600)),
                  ),
                  ?streak,
                ],
              ),
              const SizedBox(height: 10),
              Text(
                question.question ?? context.tr('Responde la pregunta de hoy'),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: LuminaFaithDesignSystem.interText(17, weight: FontWeight.w600, height: 1.35),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: onAnswer,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                child: Text(context.tr('Responder ahora')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
