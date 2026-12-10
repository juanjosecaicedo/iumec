import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../motion/challenge_burst.dart';
import '../motion/challenge_confetti.dart';
import '../motion/challenge_motion.dart';
import 'challenge_glyph.dart';

/// The big icon, headline and reward of one celebration.
class ChallengeCelebrationView extends StatelessWidget {
  final ChallengeEvent event;

  const ChallengeCelebrationView({super.key, required this.event});

  static const _roman = ['I', 'II', 'III', 'IV', 'V'];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final level = _roman[((event.level ?? 1) - 1).clamp(0, 4)];
    final (ChallengeGlyphKind glyph, String kicker, String title, String body, String? reward) = switch (event.type) {
      ChallengeEvent.milestone => (
          ChallengeGlyphKind.flame,
          context.tr('Hito de racha'),
          context.tr('¡{n} días seguidos!').replaceAll('{n}', '${event.days}'),
          context.tr('Tu constancia buscando la Palabra cada día da fruto.'),
          null,
        ),
      ChallengeEvent.badgeEarned => (
          ChallengeGlyphKind.medal,
          context.tr('Nueva insignia'),
          '${event.name ?? ''} $level',
          context.tr('Sigue respondiendo para subir de nivel.'),
          null,
        ),
      ChallengeEvent.freezeUsed => (
          ChallengeGlyphKind.shield,
          context.tr('Protector usado'),
          context.tr('Tu racha sigue viva'),
          context.tr('Un día quedó sin responder, pero un protector cuidó tu racha.'),
          context.tr('Te quedan {n}').replaceAll('{n}', '${event.freezes ?? 0}'),
        ),
      _ => (
          ChallengeGlyphKind.gift,
          context.tr('Misiones completadas'),
          context.tr('¡Cofre abierto!'),
          context.tr('Completaste todas las misiones de hoy.'),
          '+${event.points ?? 0} pts',
        ),
    };
    final calm = event.type == ChallengeEvent.freezeUsed;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChallengeConfetti(
          play: !calm,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.4, end: 1),
            duration: ChallengeMotion.of(context, const Duration(milliseconds: 800)),
            curve: ChallengeMotion.pop,
            builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
            child: ChallengeBurst(
              play: !calm,
              delay: const Duration(milliseconds: 260),
              rays: 12,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: calm ? cs.surfaceContainer : cs.primaryContainer,
                  border: calm ? Border.all(color: cs.outline, width: 2) : null,
                ),
                alignment: Alignment.center,
                child: ChallengeGlyph(glyph, size: 68, color: calm ? cs.onSurface : cs.primary),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(kicker.toUpperCase(), style: TextStyle(fontSize: 13, letterSpacing: 1, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
        const SizedBox(height: 8),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, height: 1.2, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Text(body, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.4, color: cs.onSurfaceVariant)),
        if (reward != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(99)),
            child: Text(reward, style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary)),
          ),
        ],
      ],
    );
  }
}
