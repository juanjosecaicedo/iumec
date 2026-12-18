import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/errors/failures.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/channel_people.dart';
import '../../../domain/entities/chat_people_target.dart';
import '../../../domain/usecases/start_member_direct_usecase.dart';
import '../../providers/team_candidates_provider.dart';
import '../../widgets/chat/candidate_list.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/songs/worship_song_search_field.dart';

/// Finds a member to write to; pops with the chat, opened or created.
class NewDirectChatScreen extends StatefulWidget {
  final TeamCandidatesProvider? provider;

  const NewDirectChatScreen({super.key, this.provider});

  @override
  State<NewDirectChatScreen> createState() => _NewDirectChatScreenState();
}

class _NewDirectChatScreenState extends State<NewDirectChatScreen> {
  static const _target = ChatPeopleTarget.direct();
  late final TeamCandidatesProvider _provider =
      widget.provider ?? sl<TeamCandidatesProvider>();
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.search(_target);
    });
  }

  @override
  void dispose() {
    if (widget.provider == null) _provider.dispose();
    super.dispose();
  }

  Future<void> _open(ChannelPerson person) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final chat = await sl<StartMemberDirectUseCase>()(person.id);
      if (mounted) Navigator.of(context).pop(chat);
    } on Failure catch (f) {
      _say(f.message);
    } catch (_) {
      _say('No se pudo abrir el chat.');
    }
  }

  void _say(String text) {
    if (!mounted) return;
    setState(() => _opening = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr(text))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WorshipScaffold(
      maxWidth: WorshipWidths.people,
      appBar: AppBar(title: Text(context.tr('Mensaje directo'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: WorshipSongSearchField(
              hintKey: 'Buscar por nombre',
              onChanged: (text) => _provider.search(_target, text),
            ),
          ),
          if (_opening) const LinearProgressIndicator(),
          Expanded(
            child: CandidateList(
              provider: _provider,
              onRetry: () => _provider.search(_target),
              onPick: _open,
            ),
          ),
        ],
      ),
    );
  }
}
