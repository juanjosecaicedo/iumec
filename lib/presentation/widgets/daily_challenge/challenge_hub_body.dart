import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_challenge_game_provider.dart';
import '../../providers/daily_challenge_provider.dart';
import 'adaptive/challenge_breakpoints.dart';
import 'challenge_message_view.dart';
import 'hub/hub_parts.dart';
import 'motion/challenge_fade_in.dart';

/// Today's hub: playing goes first and, once the day is done, the questions
/// move to the end. One column on phones, two on tablets and computers.
class ChallengeHubBody extends StatelessWidget {
  const ChallengeHubBody({super.key});

  static List<Widget> _column(List<Widget?> parts, double gap) => staggered([
        for (final part in parts)
          if (part != null) Padding(padding: EdgeInsets.only(bottom: gap), child: part),
      ]);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeProvider>();
    final game = context.watch<DailyChallengeGameProvider>();
    final today = provider.today;

    if (today == null) {
      return ListView(children: [
        if (provider.loading)
          const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
        else
          ChallengeMessageView(
            icon: Icons.cloud_off_outlined,
            title: context.tr('No pudimos cargar el reto'),
            message: provider.error,
            onRetry: provider.load,
          ),
      ]);
    }
    if (!today.enabled) {
      return ListView(children: [
        ChallengeMessageView(
          icon: Icons.event_busy_outlined,
          title: context.tr('El reto diario no está disponible en tu iglesia.'),
        ),
      ]);
    }

    final p = HubParts(context: context, today: today, stats: provider.stats, progress: game.progress, chestTouched: game.chestTouched);
    final empty = today.questions.isEmpty;
    final hero = empty
        ? ChallengeMessageView(
            icon: Icons.wb_sunny_outlined,
            title: context.tr('Hoy no hay preguntas'),
            message: context.tr('Vuelve mañana para un nuevo reto.'),
          )
        : p.hero;
    final questions = empty ? null : p.questions;

    return LayoutBuilder(builder: (context, box) {
      if (ChallengeBreakpoints.isWide(box.maxWidth)) {
        Widget half(List<Widget?> parts) => Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _column(parts, 16)),
            );
        return ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
          ChallengeReadable(
            maxWidth: 1112,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              half([hero, questions, p.competition, p.friends]),
              const SizedBox(width: 20),
              half([p.streak, p.missions, p.tiles, p.points]),
            ]),
          ),
        ]);
      }
      return ChallengeReadable(
        maxWidth: 640,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: _column([
          hero,
          if (!today.completed) questions,
          p.streak,
          p.missions,
          p.tiles,
          p.points,
          p.competition,
          p.friends,
          if (today.completed) questions,
        ], 14)),
      );
    });
  }
}
