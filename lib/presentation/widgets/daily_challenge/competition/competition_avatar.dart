import 'package:material_ui/material_ui.dart';
import 'competition_labels.dart';

/// Round initials of a member; filled when [highlighted].
class CompetitionAvatar extends StatelessWidget {
  final String name;
  final bool highlighted;
  final double size;

  const CompetitionAvatar({super.key, required this.name, this.highlighted = false, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: highlighted ? cs.primaryContainer : cs.surfaceContainer),
      child: Text(
        CompetitionLabels.initials(name),
        style: TextStyle(fontSize: size * 0.34, fontWeight: FontWeight.w800, color: highlighted ? cs.primary : cs.onSurfaceVariant),
      ),
    );
  }
}
