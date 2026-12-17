import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/channel_people.dart';
import '../../providers/team_people_provider.dart';
import '../../widgets/chat/remove_person_sheet.dart';
import '../../widgets/chat/team_info_body.dart';
import '../../widgets/chat/team_notices.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import 'add_team_people_screen.dart';

/// Who is in a team's channel; its leaders add and remove people here.
class TeamInfoScreen extends StatefulWidget {
  final int conversationId;
  final int teamId;
  final String name;
  final String? churchName;
  final ValueChanged<int> onCountChanged;
  final TeamPeopleProvider? provider;

  const TeamInfoScreen({
    super.key,
    required this.conversationId,
    required this.teamId,
    required this.name,
    required this.onCountChanged,
    this.churchName,
    this.provider,
  });

  @override
  State<TeamInfoScreen> createState() => _TeamInfoScreenState();
}

class _TeamInfoScreenState extends State<TeamInfoScreen> {
  late final TeamPeopleProvider _provider =
      widget.provider ?? sl<TeamPeopleProvider>();
  String? _notice;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    if (widget.provider == null) _provider.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    await _provider.load(widget.conversationId);
    _reportCount();
  }

  void _reportCount() {
    final people = _provider.people;
    if (mounted && people != null) widget.onCountChanged(people.count);
  }

  Future<void> _add() async {
    final added = await Navigator.of(context).push<List<ChannelPerson>>(
      MaterialPageRoute(
        builder: (_) =>
            AddTeamPeopleScreen(teamId: widget.teamId, teamName: widget.name),
      ),
    );
    if (!mounted || added == null || added.isEmpty) return;
    setState(() => _notice = addedPeopleNotice(context, added));
    await _load();
  }

  Future<void> _remove(ChannelPerson person) async {
    if (!await confirmRemovePerson(context, person.name) || !mounted) return;
    final error = await _provider.remove(widget.teamId, person);
    if (!mounted) return;
    setState(
      () => _notice = removedPersonNotice(context, person.name, error),
    );
    _reportCount();
  }

  @override
  Widget build(BuildContext context) => WorshipScaffold(
    maxWidth: WorshipWidths.people,
    appBar: AppBar(title: Text(context.tr('Equipo'))),
    body: TeamInfoBody(
      provider: _provider,
      name: widget.name,
      churchName: widget.churchName,
      notice: _notice,
      onRetry: _load,
      onAdd: _add,
      onRemove: _remove,
    ),
  );
}
