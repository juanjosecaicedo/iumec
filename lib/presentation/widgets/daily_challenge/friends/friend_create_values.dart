import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/friend_challenge.dart';

/// What the member has chosen for a new challenge so far.
class FriendCreateValues extends ChangeNotifier {
  final TextEditingController name = TextEditingController();
  final TextEditingController team = TextEditingController();
  String cover = 'star';
  bool teams = true;
  bool network = false;
  int size = 6;
  int players = 20;
  DateTime start = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
  late DateTime end = start.add(const Duration(days: 13));

  FriendCreateValues() {
    // The preview shows the name while it is written.
    name.addListener(notifyListeners);
  }

  int get days => end.difference(start).inDays + 1;

  void setCover(String value) => _set(() => cover = value);
  void setTeams(bool value) => _set(() => teams = value);
  void setNetwork(bool value) => _set(() => network = value);
  void setSize(int value) => _set(() => size = value);
  void setPlayers(int value) => _set(() => players = value);
  void setDates(DateTime from, DateTime to) => _set(() {
        start = from;
        end = to;
      });

  void _set(VoidCallback change) {
    change();
    notifyListeners();
  }

  FriendChallengeDraft draft(FriendRules rules) => FriendChallengeDraft(
        name: name.text,
        cover: cover,
        isTeams: teams,
        network: network,
        startsOn: start,
        endsOn: end,
        teamSize: size.clamp(2, rules.teamMax),
        teamName: team.text,
        maxParticipants: players.clamp(3, rules.soloMax),
      );

  @override
  void dispose() {
    name.dispose();
    team.dispose();
    super.dispose();
  }
}
