import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge_summary.dart';
import '../../../domain/entities/word_search_map.dart';
import 'home_challenge_card.dart';
import 'home_game_tile.dart';

/// Today's challenge and the word search side by side; while there is a
/// question to answer, it comes first and takes the whole width.
class HomeGames extends StatelessWidget {
  final DailyChallengeToday? challenge;
  final WordSearchMap? wordSearch;
  final VoidCallback onOpenChallenge;
  final VoidCallback onAnswer;
  final VoidCallback onOpenWordSearch;

  const HomeGames({
    super.key,
    required this.challenge,
    required this.wordSearch,
    required this.onOpenChallenge,
    required this.onAnswer,
    required this.onOpenWordSearch,
  });

  @override
  Widget build(BuildContext context) {
    final today = challenge;
    final question = today?.current;
    final tiles = [
      if (today != null && question == null) _challengeTile(context, today),
      if (wordSearch != null) _wordSearchTile(context, wordSearch!),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (today != null && question != null)
          HomeChallengeCard(
            question: question,
            streak: _streak(context, today),
            onOpen: onOpenChallenge,
            onAnswer: onAnswer,
          ),
        if (tiles.isNotEmpty)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [for (final tile in tiles) Expanded(child: tile)],
            ),
          ),
      ],
    );
  }

  Widget? _streak(BuildContext context, DailyChallengeToday today) {
    final cs = Theme.of(context).colorScheme;
    final days = today.stats.currentStreak;
    if (days == 0) return null;
    return HomeGameScore(
      icon: Icons.local_fire_department_outlined,
      iconColor: cs.primary,
      textColor: cs.primary,
      value: days,
      label: context.tr('Racha'),
    );
  }

  Widget _challengeTile(BuildContext context, DailyChallengeToday today) => HomeGameTile(
    icon: Icons.emoji_events_outlined,
    score: _streak(context, today),
    title: context.tr('Reto de hoy'),
    detail: context.tr('Completado'),
    onTap: onOpenChallenge,
  );

  Widget _wordSearchTile(BuildContext context, WordSearchMap map) {
    final next = map.next;
    return HomeGameTile(
      icon: Icons.grid_on_rounded,
      score: HomeGameScore(
        icon: Icons.star_rounded,
        iconColor: LuminaFaithDesignSystem.starYellow,
        value: map.stats.totalStars,
        label: context.tr('Estrellas'),
      ),
      title: context.tr('Sopa bíblica'),
      detail: next == null
          ? context.tr('Terminaste todos los niveles')
          : context.tr('Nivel {n}').replaceAll('{n}', '${next.number}'),
      onTap: onOpenWordSearch,
    );
  }
}
