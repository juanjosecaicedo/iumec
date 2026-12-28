import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/chat_poll.dart';

/// How long the message stays pinned: 24 hours, 7 days or 30 days.
Future<ChatPinDuration?> pickChatPinDuration(BuildContext context) => showModalBottomSheet<ChatPinDuration>(
  context: context,
  showDragHandle: true,
  constraints: const BoxConstraints(maxWidth: 560),
  builder: (sheet) => const _PinDuration(),
);

class _PinDuration extends StatefulWidget {
  const _PinDuration();

  @override
  State<_PinDuration> createState() => _PinDurationState();
}

class _PinDurationState extends State<_PinDuration> {
  ChatPinDuration _value = ChatPinDuration.week;

  static const _labels = {
    ChatPinDuration.day: '24 horas',
    ChatPinDuration.week: '7 días',
    ChatPinDuration.month: '30 días',
  };

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.tr('Fijar mensaje'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(context.tr('Todos lo verán arriba del chat. Puedes quitarlo cuando quieras.'), style: TextStyle(color: muted)),
          const SizedBox(height: 8),
          for (final d in ChatPinDuration.values)
            Semantics(
              selected: d == _value,
              inMutuallyExclusiveGroup: true,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 48,
                onTap: () => setState(() => _value = d),
                leading: Icon(
                  d == _value ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: d == _value ? Theme.of(context).colorScheme.primary : muted,
                ),
                title: Text(context.tr(_labels[d]!)),
              ),
            ),
          Text(context.tr('Hasta 3 mensajes fijados por chat. Al fijar un cuarto, se quita el más antiguo.'),
              style: TextStyle(fontSize: 12, color: muted)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.tr('Cancelar')))),
            const SizedBox(width: 12),
            Expanded(child: FilledButton.tonal(onPressed: () => Navigator.of(context).pop(_value), child: Text(context.tr('Fijar')))),
          ]),
        ]),
      ),
    );
  }
}
