import 'package:material_ui/material_ui.dart';

/// App bar title for the two creation steps, with a two-part progress bar.
class FriendStepHeader extends StatelessWidget {
  final int step;
  final String title;
  final String subtitle;

  const FriendStepHeader({super.key, required this.step, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
      Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      SizedBox(
        width: 160,
        child: Row(children: [
          for (var i = 1; i <= 2; i++) ...[
            if (i > 1) const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: i <= step ? cs.primary : cs.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ],
        ]),
      ),
    ]);
  }
}
