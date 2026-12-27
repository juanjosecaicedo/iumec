import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// One dot per word, colored as they are found, with the count; while
/// dragging, the letters being selected in the color the word would take.
class WsGameProgress extends StatelessWidget {
  final int found;
  final int total;
  final String selection;

  /// The level is being sent.
  final bool busy;

  const WsGameProgress({super.key, required this.found, required this.total, required this.selection, this.busy = false});

  @override
  Widget build(BuildContext context) {
    final sky = LuminaFaithDesignSystem.wordSky(context);
    final dot = total > 8 ? 7.0 : 11.0;
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          for (var i = 0; i < total; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 4),
              width: dot,
              height: dot,
              decoration: BoxDecoration(shape: BoxShape.circle, color: i < found ? LuminaFaithDesignSystem.wordTone(i) : sky.dot),
            ),
          const SizedBox(width: 6),
          Expanded(
            child: selection.isEmpty
                ? Text(
                    context.tr('{n} de {total} palabras').replaceAll('{n}', '$found').replaceAll('{total}', '$total'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: sky.muted),
                  )
                : Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(fit: BoxFit.scaleDown, child: _Selection(text: selection, color: LuminaFaithDesignSystem.wordTone(found))),
                  ),
          ),
          if (busy) SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: sky.muted)),
        ],
      ),
    );
  }
}

class _Selection extends StatelessWidget {
  final String text;
  final Color color;

  const _Selection({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 3)),
    );
  }
}
