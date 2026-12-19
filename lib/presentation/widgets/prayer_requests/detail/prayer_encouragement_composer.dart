import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Quick replies and a short message box to encourage the author.
class PrayerEncouragementComposer extends StatefulWidget {
  final int maxLength;
  final bool sending;
  final Future<bool> Function(String body) onSend;

  const PrayerEncouragementComposer({
    super.key,
    required this.maxLength,
    required this.sending,
    required this.onSend,
  });

  @override
  State<PrayerEncouragementComposer> createState() => _PrayerEncouragementComposerState();
}

class _PrayerEncouragementComposerState extends State<PrayerEncouragementComposer> {
  final _ctrl = TextEditingController();
  static const _quick = ['Estoy orando por ti', 'Dios es fiel', 'Cuenta conmigo'];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final body = text.trim();
    if (body.isEmpty || widget.sending) return;
    if (await widget.onSend(body) && mounted) _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(color: cs.surface, border: Border(top: BorderSide(color: cs.outlineVariant))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final text in _quick) ...[
                  ActionChip(label: Text(context.tr(text)), onPressed: () => _send(context.tr(text))),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  maxLength: widget.maxLength,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _send,
                  decoration: InputDecoration(
                    hintText: context.tr('Escribe un mensaje de ánimo…'),
                    counterText: '',
                    filled: true,
                    fillColor: cs.surfaceContainer,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: context.tr('Enviar'),
                onPressed: widget.sending ? null : () => _send(_ctrl.text),
                icon: const Icon(Icons.send_outlined),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
