import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/utils/color_utils.dart';
import '../../../../../core/utils/worship_chat_time.dart';
import '../../../../../domain/entities/chat_poll.dart';
import '../../common/worship_avatar.dart';

/// Who voted for each option, as in WhatsApp: votes are never anonymous.
Future<void> openChatPollVotes(BuildContext context, ChatPoll poll) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (sheet) => _ChatPollVotes(poll),
);

class _ChatPollVotes extends StatelessWidget {
  final ChatPoll poll;
  const _ChatPollVotes(this.poll);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final mode = context.tr(poll.allowsMultiple ? 'Encuesta · varias respuestas' : 'Encuesta · una respuesta');
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(poll.question, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text('${context.tr(poll.voters == 1 ? '1 persona votó' : '{n} personas votaron').replaceAll('{n}', '${poll.voters}')} · $mode',
              style: TextStyle(color: cs.onSurfaceVariant)),
          for (final o in poll.options) ...[
            const Divider(height: 24),
            Row(children: [
              Expanded(child: Text(o.text, style: const TextStyle(fontWeight: FontWeight.w600))),
              Text(context.tr('{n} votos').replaceAll('{n}', '${o.votes.length}'),
                  style: TextStyle(color: cs.onSurfaceVariant)),
            ]),
            for (final v in o.votes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: WorshipAvatar(v.name, size: 36, avatarUrl: v.avatarUrl, ring: true,
                    color: v.color == null ? null : parseHexColor(v.color!)),
                title: Text(v.name),
                trailing: v.votedAt == null ? null : Text(worshipChatHour(v.votedAt!, locale),
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ),
          ],
        ],
      ),
    );
  }
}
