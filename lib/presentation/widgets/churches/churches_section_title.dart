import 'package:material_ui/material_ui.dart';

/// A small uppercase label above a group of churches. With no [text] it only
/// adds the space.
class ChurchesSectionTitle extends StatelessWidget {
  final String? text;
  final double margin;

  const ChurchesSectionTitle({super.key, required this.text, required this.margin});

  @override
  Widget build(BuildContext context) {
    final label = text;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(margin, 16, margin, 10),
      sliver: SliverToBoxAdapter(
        child: label == null
            ? const SizedBox.shrink()
            : Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
      ),
    );
  }
}
