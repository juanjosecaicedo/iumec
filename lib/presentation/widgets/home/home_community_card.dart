import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// A prayer request or a testimony on the home: what it is, its words, its
/// author with the action, and the way to all of them.
class HomeCommunityCard extends StatelessWidget {
  final String kind;
  final String category;
  final String title;
  final TextStyle titleStyle;
  final String text;
  final int textLines;

  /// A gray card instead of a white one with a border.
  final bool filled;
  final Widget author;
  final VoidCallback onOpen;
  final String allLabel;
  final VoidCallback onViewAll;

  const HomeCommunityCard({
    super.key,
    required this.kind,
    required this.category,
    required this.title,
    required this.titleStyle,
    required this.text,
    required this.textLines,
    required this.author,
    required this.onOpen,
    required this.allLabel,
    required this.onViewAll,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const inter = LuminaFaithDesignSystem.interText;
    return Material(
      color: filled ? cs.surfaceContainer : cs.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: filled ? BorderSide.none : BorderSide(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onOpen,
            // It would tint only this part, splitting the card in two tones.
            hoverColor: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(kind, style: inter(14, weight: FontWeight.w600)),
                      if (category.isNotEmpty) Text(category, style: inter(14, color: cs.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(title, maxLines: 3, overflow: TextOverflow.ellipsis, style: titleStyle),
                  SizedBox(height: filled ? 8 : 6),
                  Text(
                    text,
                    maxLines: textLines,
                    overflow: TextOverflow.ellipsis,
                    style: inter(15, height: 1.45, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 18),
                  author,
                ],
              ),
            ),
          ),
          Divider(height: 1, color: filled ? cs.outline : null),
          InkWell(
            onTap: onViewAll,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(child: Text(allLabel, style: inter(14, weight: FontWeight.w600))),
                  Icon(Icons.arrow_forward_rounded, size: 20, color: cs.onSurface),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
