import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/word_search_play.dart';
import 'ws_card.dart';

/// The verses of the level's words.
class WsResultVerses extends StatelessWidget {
  final List<WordSearchVerse> verses;

  const WsResultVerses({super.key, required this.verses});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final withVerse = verses.where((v) => v.reference != null).toList();
    if (withVerse.isEmpty) return const SizedBox.shrink();
    return WsCard(
      color: LuminaFaithDesignSystem.wordSky(context).card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('VERSÍCULOS DE ESTE NIVEL'),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: cs.onSurfaceVariant),
          ),
          for (final v in withVerse)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outlineVariant))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(v.display, style: const TextStyle(fontWeight: FontWeight.w600))),
                      Text(v.reference!, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                    ],
                  ),
                  if (v.verseText != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text('«${v.verseText}»', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
