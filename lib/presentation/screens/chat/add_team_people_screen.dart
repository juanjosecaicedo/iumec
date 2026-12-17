import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/team_candidates_provider.dart';
import '../../widgets/chat/add_people_bar.dart';
import '../../widgets/chat/candidate_list.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/songs/worship_song_search_field.dart';

/// A leader picks people of their church; pops with the ones added.
class AddTeamPeopleScreen extends StatefulWidget {
  final int teamId;
  final String teamName;
  final TeamCandidatesProvider? provider;

  const AddTeamPeopleScreen({
    super.key,
    required this.teamId,
    required this.teamName,
    this.provider,
  });

  @override
  State<AddTeamPeopleScreen> createState() => _AddTeamPeopleScreenState();
}

class _AddTeamPeopleScreenState extends State<AddTeamPeopleScreen> {
  late final TeamCandidatesProvider _provider =
      widget.provider ?? sl<TeamCandidatesProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.search(widget.teamId);
    });
  }

  @override
  void dispose() {
    if (widget.provider == null) _provider.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final added = await _provider.save();
    if (added != null && mounted) Navigator.of(context).pop(added);
  }

  @override
  Widget build(BuildContext context) {
    return WorshipScaffold(
      maxWidth: WorshipWidths.people,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Agregar personas')),
            Text(
              context
                  .tr('Al equipo {name}')
                  .replaceAll('{name}', widget.teamName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: WorshipSongSearchField(
              hintKey: 'Buscar en mi iglesia',
              onChanged: (text) => _provider.search(widget.teamId, text),
            ),
          ),
          Expanded(
            child: CandidateList(
              provider: _provider,
              onRetry: () => _provider.search(widget.teamId),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AddPeopleBar(provider: _provider, onSave: _save),
    );
  }
}
