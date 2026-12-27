import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/cells/cell_panel.dart';
import '../../widgets/daily_challenge/cells/cell_picker.dart';
import '../../widgets/daily_challenge/cells/cell_scene.dart';
import '../../widgets/daily_challenge/challenge_message_view.dart';
import '../../widgets/games/game_feel.dart';
import '../../widgets/games/game_sound_button.dart';
import '../../widgets/games/stage/game_stage_bar.dart';
import '../../widgets/games/stage/game_stage_layout.dart';
import '../../widgets/games/stage/game_stage_pending.dart';

/// The cell competitions the member's cells take part in.
class DailyChallengeGroupsScreen extends StatefulWidget {
  const DailyChallengeGroupsScreen({super.key});

  @override
  State<DailyChallengeGroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<DailyChallengeGroupsScreen> {
  int _picked = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyChallengeGameDetailsProvider>().loadGroups();
    });
  }

  void _pick(int i) {
    GameFeel.solo(GameSound.tap);
    setState(() => _picked = i);
  }

  @override
  Widget build(BuildContext context) {
    final details = context.watch<DailyChallengeGameDetailsProvider>();
    final competitions = details.groups.value;
    if (competitions == null) return GameStagePending(title: 'Reto de células', data: details.groups, onRetry: details.loadGroups);

    final none = competitions.isEmpty;
    final at = none ? 0 : _picked.clamp(0, competitions.length - 1);
    return Scaffold(
      body: GameStageLayout(
        color: GamePalette.cell,
        height: none ? 110 : 266,
        fromTop: true,
        onRefresh: details.loadGroups,
        bar: const GameStageBar(title: 'Reto de células', actions: [GameSoundButton(color: Colors.white)]),
        scene: (wide) => none ? const SizedBox.shrink() : CellScene(group: competitions[at].myGroup, wide: wide),
        panel: none
            ? Center(child: ChallengeMessageView(icon: Icons.groups_outlined, title: context.tr('Tu célula no tiene competencias activas.')))
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (competitions.length > 1) CellPicker(competitions: competitions, selected: at, onSelect: _pick),
                CellPanel(competition: competitions[at]),
              ]),
      ),
    );
  }
}
