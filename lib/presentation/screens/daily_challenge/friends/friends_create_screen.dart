import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../../widgets/daily_challenge/friends/friend_cover_picker.dart';
import '../../../widgets/daily_challenge/friends/friend_create_choices.dart';
import '../../../widgets/daily_challenge/friends/friend_create_team_section.dart';
import '../../../widgets/daily_challenge/friends/friend_dates_field.dart';
import '../../../widgets/daily_challenge/friends/friend_length_validator.dart';
import '../../../widgets/daily_challenge/friends/friend_step_header.dart';
import '../daily_challenge_routes.dart';
import 'friends_invite_screen.dart';
import '../../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// Step 1 of 2: name, cover, format, who can play, dates and teams.
class FriendsCreateScreen extends StatefulWidget {
  const FriendsCreateScreen({super.key});

  @override
  State<FriendsCreateScreen> createState() => _FriendsCreateScreenState();
}

class _FriendsCreateScreenState extends State<FriendsCreateScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _team = TextEditingController();
  String _cover = 'star';
  bool _teams = true;
  bool _network = false;
  int _size = 6;
  int _max = 20;
  late DateTime _start = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
  late DateTime _end = _start.add(const Duration(days: 13));

  void _setDates(DateTime start, DateTime end) => setState(() {
        _start = start;
        _end = end;
      });

  @override
  void dispose() {
    _name.dispose();
    _team.dispose();
    super.dispose();
  }

  void _next(FriendRules rules) {
    if (!_form.currentState!.validate()) return;
    pushDailyChallenge(
      context,
      FriendsInviteScreen(
        draft: FriendChallengeDraft(
          name: _name.text, cover: _cover, isTeams: _teams, network: _network, startsOn: _start, endsOn: _end,
          teamSize: _size.clamp(2, rules.teamMax), teamName: _team.text, maxParticipants: _max.clamp(3, rules.soloMax),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rules = context.watch<FriendChallengeProvider>().list.value?.rules ?? const FriendRules();

    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 10),
          child: Text(context.tr(text), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        );

    return Scaffold(
      appBar: AppBar(title: FriendStepHeader(step: 1, title: context.tr('Crear un reto'), subtitle: context.tr('Paso 1 de 2 · El reto'))),
      body: ChallengeReadable(child: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
          label('Nombre del reto'),
          TextFormField(
            controller: _name, maxLength: 60, validator: (v) => friendLengthError(context, v, 3, 60),
            decoration: InputDecoration(hintText: context.tr('Ej.: Duelo de Adviento'), border: const OutlineInputBorder()),
          ),
          label('Portada'),
          FriendCoverPicker(value: _cover, onChanged: (c) => setState(() => _cover = c)),
          FriendCreateChoices(isTeams: _teams, network: _network, networkAllowed: rules.network,
              onTeams: (v) => setState(() => _teams = v), onNetwork: (v) => setState(() => _network = v)),
          label('Duración'),
          FriendDatesField(start: _start, end: _end, minDays: rules.minDays, maxDays: rules.maxDays, onChanged: _setDates),
          FriendCreateTeamSection(
            isTeams: _teams, teamName: _team, size: _size, maxSize: rules.teamMax, players: _max, maxPlayers: rules.soloMax, bonus: rules.bonus,
            onSize: (v) => setState(() => _size = v), onPlayers: (v) => setState(() => _max = v), validator: (v) => friendLengthError(context, v, 2, 40),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => _next(rules),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            child: Text(context.tr('Siguiente: invitar')),
          ),
        ]),
      )),
    );
  }
}
