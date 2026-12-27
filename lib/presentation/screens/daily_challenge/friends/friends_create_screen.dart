import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../../widgets/daily_challenge/friends/friend_create_form.dart';
import '../../../widgets/daily_challenge/friends/friend_create_values.dart';
import '../../../widgets/daily_challenge/friends/friend_labels.dart';
import '../../../widgets/daily_challenge/friends/friend_preview.dart';
import '../../../widgets/daily_challenge/friends/friend_step_bar.dart';
import '../../../widgets/daily_challenge/friends/friend_tint.dart';
import '../../../widgets/games/game_feel.dart';
import '../../../widgets/games/stage/game_beams.dart';
import '../../../widgets/games/stage/game_stage_layout.dart';
import '../daily_challenge_routes.dart';
import 'friends_invite_screen.dart';

/// Step 1 of 2: name, cover, format, who can play, dates and teams. The
/// stage shows the challenge as it takes shape.
class FriendsCreateScreen extends StatefulWidget {
  const FriendsCreateScreen({super.key});

  @override
  State<FriendsCreateScreen> createState() => _FriendsCreateScreenState();
}

class _FriendsCreateScreenState extends State<FriendsCreateScreen> {
  final _form = GlobalKey<FormState>();
  final _values = FriendCreateValues();

  @override
  void dispose() {
    _values.dispose();
    super.dispose();
  }

  void _next(FriendRules rules) {
    if (!_form.currentState!.validate()) {
      GameFeel.solo(GameSound.miss);
      // The names are above the button, maybe out of sight.
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('Revisa los nombres del reto y del equipo.'))));
      return;
    }
    GameFeel.solo(GameSound.tap);
    pushDailyChallenge(context, FriendsInviteScreen(draft: _values.draft(rules)));
  }

  String _detail(FriendRules rules) {
    final v = _values;
    final who = v.teams
        ? FriendLabels.t(context, 'Equipos de hasta {n}', {'n': v.size.clamp(2, rules.teamMax)})
        : FriendLabels.t(context, 'Hasta {n} personas', {'n': v.players.clamp(3, rules.soloMax)});
    final long = switch (v.days) {
      7 => context.tr('1 semana'),
      14 => context.tr('2 semanas'),
      30 => context.tr('1 mes'),
      _ => FriendLabels.t(context, '{n} días', {'n': v.days}),
    };
    return '$who · $long';
  }

  @override
  Widget build(BuildContext context) {
    final rules = context.watch<FriendChallengeProvider>().list.value?.rules ?? const FriendRules();
    return Scaffold(
      body: Form(
        key: _form,
        child: ListenableBuilder(
          listenable: _values,
          builder: (context, _) => FriendTint(
            cover: _values.cover,
            builder: (tone) => GameStageLayout(
              color: tone,
              height: 262,
              fromTop: true,
              bar: FriendStepBar(step: 1, title: 'Crear un reto', kicker: context.tr('Paso 1 de 2')),
              backdrop: const GameBeams(),
              scene: (wide) => FriendPreview(
                cover: _values.cover,
                name: _values.name.text.trim().isEmpty ? context.tr('Tu reto') : _values.name.text.trim(),
                detail: _detail(rules),
                wide: wide,
              ),
              panel: FriendCreateForm(values: _values, rules: rules, tone: tone, onNext: () => _next(rules)),
            ),
          ),
        ),
      ),
    );
  }
}
