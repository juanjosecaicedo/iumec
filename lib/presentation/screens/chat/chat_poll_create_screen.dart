import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/chat_poll.dart';
import '../../widgets/worship/chat/polls/chat_poll_options_editor.dart';

/// What the new poll asks; null when the member cancels.
typedef ChatPollDraft = ({String question, List<String> options, bool allowsMultiple});

Future<ChatPollDraft?> openChatPollCreate(BuildContext context) => Navigator.of(context).push<ChatPollDraft>(
  MaterialPageRoute(fullscreenDialog: true, builder: (_) => const ChatPollCreateScreen()),
);

/// New poll: a question, 2 to 12 options and whether more than one may be picked.
class ChatPollCreateScreen extends StatefulWidget {
  const ChatPollCreateScreen({super.key});

  @override
  State<ChatPollCreateScreen> createState() => _ChatPollCreateScreenState();
}

class _ChatPollCreateScreenState extends State<ChatPollCreateScreen> {
  final _form = GlobalKey<FormState>();
  final _question = TextEditingController();
  final _options = [TextEditingController(), TextEditingController()];
  bool _multiple = false;

  @override
  void dispose() {
    _question.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  void _send() {
    if (!(_form.currentState?.validate() ?? false)) return;
    final options = [for (final c in _options) if (c.text.trim().isNotEmpty) c.text.trim()];
    Navigator.of(context).pop((question: _question.text.trim(), options: options, allowsMultiple: _multiple));
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Nueva encuesta')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonal(onPressed: _send, child: Text(context.tr('Enviar'))),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                TextFormField(
                  controller: _question,
                  autofocus: true,
                  maxLength: 255,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: context.tr('Pregunta'), counterText: ''),
                  validator: (v) => (v ?? '').trim().isEmpty ? context.tr('Escribe la pregunta') : null,
                ),
                const SizedBox(height: 20),
                ChatPollOptionsEditor(
                  options: _options,
                  max: ChatPoll.maxOptions,
                  onChanged: () => setState(() {}),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  value: _multiple,
                  onChanged: (v) => setState(() => _multiple = v),
                  title: Text(context.tr('Permitir varias respuestas')),
                  subtitle: Text(context.tr('Cada persona puede elegir más de una opción')),
                ),
                const SizedBox(height: 8),
                Text(context.tr('Todos en el chat ven quién votó por cada opción.'), style: TextStyle(color: muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
