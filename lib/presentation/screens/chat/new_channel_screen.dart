import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/errors/failures.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/channel_people.dart';
import '../../../domain/entities/chat_people_target.dart';
import '../../../domain/usecases/create_member_channel_usecase.dart';
import '../../widgets/chat/new_channel_form.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import 'pick_people.dart';

/// Names a channel and chooses who is in it: people one picks, or a whole
/// team one leads. Pops with the new chat.
class NewChannelScreen extends StatefulWidget {
  /// Teams the member leads: (team id, name).
  final List<(int, String)> ledTeams;

  const NewChannelScreen({super.key, this.ledTeams = const []});

  @override
  State<NewChannelScreen> createState() => _NewChannelScreenState();
}

class _NewChannelScreenState extends State<NewChannelScreen> {
  final _name = TextEditingController();
  int? _teamId;
  List<ChannelPerson> _people = [];
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await pickPeopleToAdd(
      context,
      const ChatPeopleTarget.newChannel(),
      context.tr('Al canal nuevo'),
    );
    if (picked != null && mounted) {
      final known = {for (final p in _people) p.id};
      setState(() => _people = [..._people, ...picked.where((p) => !known.contains(p.id))]);
    }
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'Escribe un nombre de al menos 2 letras.');
      return;
    }
    setState(() => (_saving, _error) = (true, null));
    try {
      final chat = await sl<CreateMemberChannelUseCase>()(
        name,
        teamId: _teamId,
        memberIds: [for (final p in _people) p.id],
      );
      if (mounted) Navigator.of(context).pop(chat);
    } on Failure catch (f) {
      if (mounted) setState(() => (_saving, _error) = (false, f.message));
    } catch (_) {
      if (mounted) setState(() => (_saving, _error) = (false, 'No se pudo crear el canal.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return WorshipScaffold(
      maxWidth: WorshipWidths.people,
      appBar: AppBar(title: Text(context.tr('Canal nuevo'))),
      body: NewChannelForm(
        name: _name,
        ledTeams: widget.ledTeams,
        teamId: _teamId,
        people: _people,
        error: _error,
        onTeamChanged: (id) => setState(() => _teamId = id),
        onPick: _pick,
        onRemove: (p) => setState(() => _people = [..._people]..remove(p)),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving ? null : _create,
            child: Text(context.tr('Crear canal')),
          ),
        ),
      ),
    );
  }
}
