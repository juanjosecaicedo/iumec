import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/chat_people_target.dart';
import '../../providers/team_people_provider.dart';
import '../../widgets/chat/team_info_app_bar.dart';
import '../../widgets/chat/team_info_body.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import 'team_info_actions.dart';

/// Who is in a team's or a channel's chat; whoever manages it adds and
/// removes people here.
class TeamInfoScreen extends StatefulWidget {
  final int conversationId;
  final ChatPeopleTarget target;
  final String name;
  final String? churchName;
  final ValueChanged<int> onCountChanged;

  /// A team's extra channel is its whole team: nobody is added there.
  final bool editablePeople;
  final ValueChanged<String>? onRenamed;
  final TeamPeopleProvider? provider;
  final Widget? photo; // the group's, with its camera for whoever manages it

  const TeamInfoScreen({
    super.key,
    required this.conversationId,
    required this.target,
    required this.name,
    required this.onCountChanged,
    this.churchName,
    this.editablePeople = true,
    this.onRenamed,
    this.provider,
    this.photo,
  });

  @override
  State<TeamInfoScreen> createState() => _TeamInfoScreenState();
}

class _TeamInfoScreenState extends State<TeamInfoScreen>
    with TeamInfoActions<TeamInfoScreen> {
  late final TeamPeopleProvider _provider =
      widget.provider ?? sl<TeamPeopleProvider>();
  late String _name = widget.name;

  @override
  TeamPeopleProvider get peopleProvider => _provider;
  @override
  ChatPeopleTarget get peopleTarget => widget.target;
  @override
  int get conversationId => widget.conversationId;
  @override
  String get chatName => _name;
  @override
  ValueChanged<int> get onCountChanged => widget.onCountChanged;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => loadPeople());
  }

  @override
  void dispose() {
    if (widget.provider == null) _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WorshipScaffold(
      maxWidth: WorshipWidths.people,
      appBar: teamInfoAppBar(
        context,
        isChannel: isChannel,
        provider: _provider,
        conversationId: widget.conversationId,
        name: _name,
        canLeave: widget.editablePeople,
        onRenamed: (name) {
          setState(() => _name = name);
          widget.onRenamed?.call(name);
        },
      ),
      body: TeamInfoBody(
        provider: _provider,
        name: _name,
        churchName: widget.churchName,
        notice: notice,
        editablePeople: widget.editablePeople,
        onRetry: loadPeople,
        onAdd: addPeople,
        onRemove: removePerson,
        photo: widget.photo,
      ),
    );
  }
}
