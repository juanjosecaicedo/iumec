import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// One hidden word: what the member put and, when wrong, the right word.
class ChallengePassageWordRow extends StatelessWidget {
  final String given;
  final String expected;
  final bool right;

  const ChallengePassageWordRow({super.key, required this.given, required this.expected, required this.right});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outlineVariant))),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(shape: BoxShape.circle, color: right ? cs.primaryContainer : cs.errorContainer),
            child: Icon(right ? Icons.check_rounded : Icons.close_rounded, size: 16, color: right ? cs.primary : cs.onErrorContainer),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              given.isEmpty ? '—' : given,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                decoration: right ? null : TextDecoration.lineThrough,
                color: right ? cs.onSurface : cs.onSurfaceVariant,
              ),
            ),
          ),
          if (!right)
            Text(
              context.tr('Era «{word}»').replaceAll('{word}', expected),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface),
            ),
        ],
      ),
    );
  }
}
