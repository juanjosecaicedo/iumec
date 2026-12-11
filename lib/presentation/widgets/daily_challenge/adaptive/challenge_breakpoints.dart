import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// The daily challenge's window sizes: phone, tablet portrait, tablet
/// landscape and computer. 600 and 840 come from the design system; from 1200
/// the module gets its own side menu.
enum ChallengeWindow { compact, medium, expanded, large }

abstract final class ChallengeBreakpoints {
  static const double large = 1200;

  /// The widest a column of reading (lists, cards, text) gets.
  static const double readable = 760;

  /// The widest the two panes of a question or result get together.
  static const double split = 1200;

  static ChallengeWindow of(double width) {
    if (width >= large) return ChallengeWindow.large;
    if (width >= LuminaFaithDesignSystem.expandedBreakpoint) return ChallengeWindow.expanded;
    if (width >= LuminaFaithDesignSystem.compactBreakpoint) return ChallengeWindow.medium;
    return ChallengeWindow.compact;
  }

  /// Room for two panes side by side.
  static bool isWide(double width) => width >= LuminaFaithDesignSystem.expandedBreakpoint;
}

/// Keeps a screen's content at a comfortable reading width, centred, on
/// tablets and computers. On phones it changes nothing.
class ChallengeReadable extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ChallengeReadable({super.key, required this.child, this.maxWidth = ChallengeBreakpoints.readable});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}
