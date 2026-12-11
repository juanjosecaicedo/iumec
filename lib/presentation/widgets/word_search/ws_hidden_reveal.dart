import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_play.dart';
import 'ws_card.dart';

/// The hidden message revealed, and whether the member found it.
class WsHiddenReveal extends StatelessWidget {
  final WordSearchHidden hidden;

  const WsHiddenReveal({super.key, required this.hidden});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return WsCard(
      color: cs.surfaceContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('MENSAJE OCULTO'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: cs.onSurfaceVariant),
                ),
              ),
              Text(
                hidden.solved ? context.tr('¡Lo descubriste!') : context.tr('No lo descubriste'),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: hidden.solved ? cs.primary : cs.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            children: [
              for (final word in hidden.message.toUpperCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty))
                Wrap(
                  spacing: 3,
                  children: [
                    for (final letter in word.split(''))
                      Container(
                        width: 22,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(6)),
                        child: Text(letter, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      ),
                  ],
                ),
            ],
          ),
          if (hidden.reference != null) ...[
            const SizedBox(height: 4),
            Text(hidden.reference!, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}
