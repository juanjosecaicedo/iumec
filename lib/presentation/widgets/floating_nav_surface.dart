import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

/// The floating capsule behind the bottom tabs. On iPhone it is glass, as in
/// iOS: see-through, with what scrolls behind it blurred. Elsewhere it is a
/// solid surface with a thin border and a soft shadow.
class FloatingNavSurface extends StatelessWidget {
  static const height = 64.0;
  static const radius = height / 2;

  final Widget child;

  const FloatingNavSurface({super.key, required this.child});

  static bool get isGlass => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final glass = isGlass;
    final shape = BorderRadius.circular(radius);
    Widget body = DecoratedBox(
      decoration: BoxDecoration(
        color: glass ? cs.surface.withValues(alpha: 0.62) : cs.surface,
        borderRadius: shape,
        border: Border.all(
          color: glass ? cs.surface.withValues(alpha: 0.7) : cs.outlineVariant,
          width: glass ? 0.5 : 1,
        ),
      ),
      child: SizedBox(height: height, child: child),
    );
    if (glass) {
      body = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: body,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: glass ? 0.14 : 0.10),
            blurRadius: glass ? 30 : 18,
            offset: Offset(0, glass ? 10 : 6),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: shape, child: body),
    );
  }
}
