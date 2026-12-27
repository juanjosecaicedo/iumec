import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../../providers/daily_challenge_game_provider.dart';
import '../../games/game_feel.dart';
import '../motion/challenge_confetti.dart';
import '../motion/challenge_count_up.dart';
import '../motion/challenge_motion.dart';
import 'challenge_chest.dart';

/// The chest of the day on its teal stage. With every mission done it waits
/// to be touched; touched, it shakes, opens and shows its points.
class MissionsScene extends StatefulWidget {
  final ChallengeMissions missions;
  final bool wide;

  const MissionsScene({super.key, required this.missions, required this.wide});

  @override
  State<MissionsScene> createState() => _MissionsSceneState();
}

class _MissionsSceneState extends State<MissionsScene> {
  static const _confetti = [GamePalette.gold, GamePalette.goldLight, LuminaFaithDesignSystem.flameOuter, Colors.white];
  bool _opening = false;
  bool _open = false;
  bool _party = false;

  @override
  void initState() {
    super.initState();
    _open = context.read<DailyChallengeGameProvider>().chestTouched;
  }

  Future<void> _touch() async {
    if (!widget.missions.chestOpened) return GameFeel.play(GameSound.tap);
    if (_opening) return;
    GameFeel.play(GameSound.chest);
    GameFeel.strong();
    setState(() {
      _opening = true;
      _open = false;
      _party = false;
    });
    context.read<DailyChallengeGameProvider>().touchChest();
    await Future<void>.delayed(ChallengeMotion.of(context, const Duration(milliseconds: 850)));
    if (!mounted) return;
    GameFeel.strong();
    setState(() {
      _opening = false;
      _open = true;
      _party = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.missions;
    final wide = widget.wide;
    final open = m.chestOpened && _open;
    final state = !m.chestOpened ? ChestState.closed : _opening ? ChestState.opening : _open ? ChestState.open : ChestState.ready;
    final title = GamePalette.title(wide ? 28 : 19, color: Colors.white);
    String fill(String text) => context.tr(text).replaceAll('{done}', '${m.chestCompleted}').replaceAll('{total}', '${m.chestTotal}').replaceAll('{n}', '${m.chestPoints}');

    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Semantics(
        button: m.chestOpened,
        label: context.tr(open ? 'Cofre abierto. Toca para verlo otra vez' : 'Abrir el cofre del día'),
        child: InkResponse(
          onTap: _touch,
          child: Stack(clipBehavior: Clip.none, children: [
            ChallengeChest(state: state, width: wide ? 300 : 176),
            if (_party)
              const Positioned.fill(child: ChallengeConfetti(delay: Duration.zero, colors: _confetti, child: SizedBox.expand())),
          ]),
        ),
      ),
      SizedBox(height: wide ? 18 : 4),
      Semantics(
        liveRegion: true,
        child: Column(children: [
          if (open)
            ChallengeCountUp(value: m.chestPoints, prefix: '+', suffix: ' ${context.tr('puntos')}', style: title)
          else
            Text(context.tr(m.chestOpened ? '¡Toca para abrirlo!' : 'Cofre del día'), style: title),
          const SizedBox(height: 2),
          Text(
            fill(open ? 'Completaste las {total} misiones de hoy' : m.chestOpened ? '{done} de {total} misiones' : '{done} de {total} misiones · +{n} pts'),
            style: GamePalette.text(14, color: Colors.white),
          ),
        ]),
      ),
    ]);
  }
}
