import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'ws_card.dart';

/// After the last word: the leftover letters, read in order, begin the
/// hidden message. The member writes it for extra points, or skips it.
class WsHiddenPanel extends StatefulWidget {
  final List<int> pattern;
  final String leftover;
  final bool busy;
  final void Function(String? answer) onSubmit;

  const WsHiddenPanel({super.key, required this.pattern, required this.leftover, required this.busy, required this.onSubmit});

  @override
  State<WsHiddenPanel> createState() => _WsHiddenPanelState();
}

class _WsHiddenPanelState extends State<WsHiddenPanel> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final letters = widget.pattern.fold<int>(0, (a, b) => a + b);
    final blanks = widget.pattern.map((n) => List.filled(n, '_').join(' ')).join('   ');
    final hint = widget.leftover.length > letters ? widget.leftover.substring(0, letters) : widget.leftover;
    return WsCard(
      color: LuminaFaithDesignSystem.wordSky(context).card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('MENSAJE OCULTO'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: cs.onSurfaceVariant)),
          const SizedBox(height: 6),
          Text(context.tr('Lee en orden las letras que sobraron: forman una frase.'), style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 10),
          Text(blanks, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(hint, style: TextStyle(fontSize: 13, letterSpacing: 2, color: cs.onSurfaceVariant)),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: context.tr('Escribe el mensaje')),
            onSubmitted: (v) => widget.onSubmit(v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton(
                onPressed: widget.busy ? null : () => widget.onSubmit(null),
                child: Text(context.tr('Saltar')),
              ),
              const Spacer(),
              FilledButton(
                onPressed: widget.busy ? null : () => widget.onSubmit(_controller.text),
                child: Text(context.tr('Descubrir')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
