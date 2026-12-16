import 'package:material_ui/material_ui.dart';

/// The green check that pops in after sending (still with reduced motion).
class SentCheckMark extends StatelessWidget {
  const SentCheckMark({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final still = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0.6, end: 1),
      duration: still ? Duration.zero : const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(color: cs.primaryContainer, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: 46, color: cs.primary),
      ),
    );
  }
}
