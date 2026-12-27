import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../../games/stage/game_bar.dart';
import 'badge_look.dart';
import 'badge_medal.dart';

/// A badge in the grid: its medal with the level won and how far the next
/// one is.
class BadgeCell extends StatelessWidget {
  final ChallengeBadge badge;
  final VoidCallback onTap;

  const BadgeCell({super.key, required this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final b = badge;
    final next = b.nextThreshold;
    final progress = next == null
        ? context.tr('Completa')
        : context.tr('{done} de {total}').replaceAll('{done}', '${b.value}').replaceAll('{total}', '$next');

    return Semantics(
      button: true,
      label: '${b.name}${b.earned ? ' ${BadgeLook.roman(b.level)}' : ''}, $progress',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Column(children: [
            Stack(clipBehavior: Clip.none, children: [
              BadgeMedal(badge: b.badge, width: 72, earned: b.earned),
              Positioned(
                right: -6,
                top: -2,
                child: Container(
                  height: 24,
                  constraints: const BoxConstraints(minWidth: 24),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: b.earned ? GamePalette.inkOnWhite : GamePalette.badgeOffPill,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: c.panel, width: 2),
                  ),
                  child: Text(
                    b.earned ? BadgeLook.roman(b.level) : '·',
                    textScaler: TextScaler.noScaling,
                    style: GamePalette.text(12, weight: FontWeight.w700, height: 1, color: Colors.white),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 5),
            Container(
              constraints: const BoxConstraints(minHeight: 32),
              alignment: Alignment.center,
              child: Text(b.name, textAlign: TextAlign.center, style: GamePalette.text(13, weight: FontWeight.w700, height: 16 / 13, color: c.ink)),
            ),
            const SizedBox(height: 5),
            SizedBox(
              width: 72,
              child: GameBar(
                value: b.earned || b.value > 0 ? b.ratio : 0,
                height: 8,
                color: b.earned ? BadgeLook.of(b.badge).color : GamePalette.badgeOff,
                track: c.soft,
              ),
            ),
            const SizedBox(height: 5),
            Text(progress, style: GamePalette.text(12, color: c.muted)),
          ]),
        ),
      ),
    );
  }
}
