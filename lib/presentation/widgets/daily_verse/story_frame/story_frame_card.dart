import 'package:material_ui/material_ui.dart';

/// The 9:16 card that holds the story in the wide viewer.
class StoryFrameCard extends StatelessWidget {
  final double width;
  final Widget child;

  const StoryFrameCard({super.key, required this.width, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width * 16 / 9,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.55), blurRadius: 60, offset: const Offset(0, 24))],
      ),
      // The card is not the whole screen: drop the device insets inside it.
      child: MediaQuery.removePadding(context: context, removeTop: true, removeBottom: true, removeLeft: true, removeRight: true, child: child),
    );
  }
}
