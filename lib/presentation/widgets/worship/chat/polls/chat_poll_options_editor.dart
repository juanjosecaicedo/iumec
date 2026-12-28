import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// The options of a new poll: added up to [max], removed while 2 remain.
/// Checks that there are at least 2 and that none repeats.
class ChatPollOptionsEditor extends StatelessWidget {
  final List<TextEditingController> options;
  final int max;
  final VoidCallback onChanged;

  const ChatPollOptionsEditor({super.key, required this.options, required this.max, required this.onChanged});

  String? _check(BuildContext context, int index, String? value) {
    final text = (value ?? '').trim().toLowerCase();
    final filled = options.where((c) => c.text.trim().isNotEmpty).length;
    if (index == 0 && filled < 2) return context.tr('Escribe al menos 2 opciones');
    if (text.isEmpty) return null;
    final repeated = options.take(index).any((c) => c.text.trim().toLowerCase() == text);
    return repeated ? context.tr('Las opciones no se pueden repetir') : null;
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(context.tr('Opciones'), style: const TextStyle(fontWeight: FontWeight.w600))),
        Text(context.tr('{n} de {max}').replaceAll('{n}', '${options.length}').replaceAll('{max}', '$max'),
            style: TextStyle(color: muted)),
      ]),
      const SizedBox(height: 8),
      for (final (i, c) in options.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: TextFormField(
                controller: c,
                maxLength: 100,
                decoration: InputDecoration(
                  hintText: context.tr('Opción {n}').replaceAll('{n}', '${i + 1}'),
                  counterText: '',
                ),
                validator: (v) => _check(context, i, v),
              ),
            ),
            if (options.length > 2)
              IconButton(
                tooltip: context.tr('Quitar la opción {n}').replaceAll('{n}', '${i + 1}'),
                style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
                onPressed: () {
                  options.removeAt(i).dispose();
                  onChanged();
                },
                icon: const Icon(Icons.close),
              ),
          ]),
        ),
      if (options.length < max)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              options.add(TextEditingController());
              onChanged();
            },
            icon: const Icon(Icons.add),
            label: Text(context.tr('Agregar opción')),
          ),
        ),
    ]);
  }
}
