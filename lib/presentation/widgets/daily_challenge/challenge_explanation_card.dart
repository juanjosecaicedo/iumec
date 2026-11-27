import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// "Para meditar": the explanation and Bible reference shown after answering.
class ChallengeExplanationCard extends StatelessWidget {
  final String? explanation;
  final String? reference;

  const ChallengeExplanationCard({super.key, this.explanation, this.reference});

  @override
  Widget build(BuildContext context) {
    final hasText = explanation?.trim().isNotEmpty ?? false;
    final hasReference = reference?.trim().isNotEmpty ?? false;
    if (!hasText && !hasReference) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Para meditar').toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          if (hasText) ...[
            const SizedBox(height: 8),
            Text(explanation!.trim(), style: const TextStyle(fontSize: 15, height: 1.5)),
          ],
          if (hasReference) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.menu_book_outlined, size: 16, color: cs.onSurface),
                const SizedBox(width: 6),
                Text(
                  reference!.trim(),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
