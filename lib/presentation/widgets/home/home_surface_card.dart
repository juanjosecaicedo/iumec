import 'package:flutter/material.dart';
import '../../../design_system.dart';

class HomeSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Clip clipBehavior;

  const HomeSurfaceCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = 18,
    this.clipBehavior = Clip.none,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      clipBehavior: clipBehavior,
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

