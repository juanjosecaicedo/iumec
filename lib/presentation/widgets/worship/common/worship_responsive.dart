import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

export 'worship_scaffold.dart';

/// Widths of the worship screens on large screens, as the home does with
/// [LuminaFaithDesignSystem.maxContentWidth]: content is centered and stops
/// growing at its width; phones keep the full width.
abstract final class WorshipWidths {
  /// Lists: agenda, songs, organize, templates, files.
  static const list = 960.0;

  /// Forms: one column of fields is easier to read narrow.
  static const form = 840.0;

  /// A song's chart: lines of lyrics should not run across the whole screen.
  static const reading = 900.0;

  /// A list of people: names and one action, easier to scan narrow.
  static const people = 640.0;

  /// Two panes (list + detail) from this width.
  static const masterDetail = 900.0;

  /// Width of the list pane in two-pane layouts.
  static const masterPane = 380.0;

  /// From here the module's tabs move from the bottom bar to a side rail.
  static const rail = LuminaFaithDesignSystem.compactBreakpoint;
}

/// [child] centered and at most [maxWidth] wide; unchanged on narrow screens.
class WorshipResponsiveBody extends StatelessWidget {
  final double maxWidth;
  final Widget child;

  const WorshipResponsiveBody({
    super.key,
    this.maxWidth = WorshipWidths.list,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth <= maxWidth) return child;
        return Center(
          child: SizedBox(
            width: maxWidth,
            height: c.maxHeight.isFinite ? c.maxHeight : null,
            child: child,
          ),
        );
      },
    );
  }
}
