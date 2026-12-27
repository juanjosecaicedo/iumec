import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/word_search_play.dart';
import '../../../design_system.dart';
import 'ws_card.dart';

/// The verse of the word just found.
class WsVerseNote extends StatelessWidget {
  final WordSearchWordItem word;

  const WsVerseNote({super.key, required this.word});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final title = [word.display.toUpperCase(), if (word.reference != null) word.reference!].join(' · ');
    return WsCard(
      color: LuminaFaithDesignSystem.wordSky(context).card,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: cs.primaryContainer,
            child: Icon(Icons.menu_book_rounded, size: 18, color: cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                if (word.verseText != null) ...[
                  const SizedBox(height: 2),
                  Text('«${word.verseText}»', style: const TextStyle(fontSize: 14, height: 1.4)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
