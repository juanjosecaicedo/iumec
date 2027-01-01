import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// Two columns on phones and three from tablets up, each row as tall as it needs.
class WrapGrid extends StatelessWidget {
  final List<Widget> children;
  const WrapGrid({super.key, required this.children});

  static const _gap = 12.0;

  /// A tablet window without the margins of the screen.
  static const _wide = LuminaFaithDesignSystem.compactBreakpoint - 32;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth < _wide ? 2 : 3;
      final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
      return Wrap(spacing: _gap, runSpacing: 20, children: [
        for (final child in children) SizedBox(width: width, child: child),
      ]);
    });
  }
}
