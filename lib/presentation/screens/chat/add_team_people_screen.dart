import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/chat_people_target.dart';
import '../../providers/team_candidates_provider.dart';
import '../../widgets/chat/add_people_bar.dart';
import '../../widgets/chat/candidate_list.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/songs/worship_song_search_field.dart';

/// Picks people of the member's church, or of the network when allowed.
class AddTeamPeopleScreen extends StatefulWidget {
  final ChatPeopleTarget target;
  final String subtitle;
  final TeamCandidatesProvider? provider;

  const AddTeamPeopleScreen({
    super.key,
    required this.target,
    required this.subtitle,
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
      if (mounted) _provider.search(widget.target);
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
    final cs = Theme.of(context).colorScheme;
    return WorshipScaffold(
      maxWidth: WorshipWidths.people,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Agregar personas')),
            Text(
              widget.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: WorshipSongSearchField(
              hintKey: 'Buscar por nombre',
              onChanged: (text) => _provider.search(widget.target, text),
            ),
          ),
          Expanded(
            child: CandidateList(
              provider: _provider,
              onRetry: () => _provider.search(widget.target),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AddPeopleBar(provider: _provider, onSave: _save),
    );
  }
}
