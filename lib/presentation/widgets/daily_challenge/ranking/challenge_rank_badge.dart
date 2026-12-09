import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// Round badge with the place: colored for the first four, gray after.
class ChallengeRankBadge extends StatelessWidget {
  final int rank;
  final double size;

  const ChallengeRankBadge({super.key, required this.rank, this.size = 32});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = LuminaFaithDesignSystem.rankTone(context, rank);
    final light = Theme.of(context).brightness == Brightness.light;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: tone?.ink ?? cs.surfaceContainer),
      child: Text(
        '$rank',
        style: TextStyle(
          fontSize: rank > 99 ? 11 : 14,
          fontWeight: FontWeight.w800,
          color: tone == null ? cs.onSurfaceVariant : (light ? cs.onPrimary : cs.surface),
        ),
      ),
    );
  }
}
