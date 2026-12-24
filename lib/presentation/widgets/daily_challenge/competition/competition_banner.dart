import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import 'competition_labels.dart';

/// The promotional 16:9 image with the kicker, name and dates over a black scrim.
/// Without an image, a plain surface with the same texts.
class CompetitionBanner extends StatelessWidget {
  final ChallengeCompetition competition;

  const CompetitionBanner({super.key, required this.competition});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = competition;
    final hasImage = c.imageUrl != null && c.imageUrl!.isNotEmpty;
    final ink = hasImage ? Colors.white : cs.onSurface;

    return ClipRRect(
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(fit: StackFit.expand, children: [
          if (hasImage)
            Image.network(webHtmlElementStrategy: WebHtmlElementStrategy.fallback, c.imageUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => ColoredBox(color: cs.surfaceContainer))
          else
            DecoratedBox(
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                border: Border.all(color: cs.outlineVariant),
                borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
              ),
            ),
          if (hasImage)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(CompetitionLabels.kicker(context, c), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ink)),
                const SizedBox(height: 2),
                Text(c.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: ink, height: 1.15)),
                Text(CompetitionLabels.range(context, c.startsOn, c.endsOn), style: TextStyle(fontSize: 14, color: ink)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
