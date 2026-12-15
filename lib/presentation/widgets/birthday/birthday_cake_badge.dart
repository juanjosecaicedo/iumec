import 'package:material_ui/material_ui.dart';

/// The cake on a green tile that pops in when it appears.
class BirthdayCakeBadge extends StatelessWidget {
  final double size;
  const BirthdayCakeBadge({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final reduce = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0.5, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.elasticOut,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(size * 0.32)),
        child: Icon(Icons.cake_outlined, size: size * 0.55, color: cs.onPrimary),
      ),
    );
  }
}
