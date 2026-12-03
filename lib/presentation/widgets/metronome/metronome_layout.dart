import 'package:material_ui/material_ui.dart';

/// Beats above the tempo and the controls; side by side when the screen is
/// wider than tall (a phone in landscape, a tablet, desktop), where a column
/// would leave the beats too short.
class MetronomeLayout extends StatelessWidget {
  final Widget beats;
  final Widget tempo;
  final Widget controls;

  const MetronomeLayout({
    super.key,
    required this.beats,
    required this.tempo,
    required this.controls,
  });

  /// Width of the tempo and controls column in the side-by-side layout.
  static const _sideWidth = 380.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final sideBySide = c.maxWidth > c.maxHeight && c.maxWidth >= 560;
        if (!sideBySide) {
          return Column(
            children: [
              Expanded(child: beats),
              const SizedBox(height: 24),
              tempo,
              const SizedBox(height: 16),
              controls,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: beats),
            const SizedBox(width: 24),
            SizedBox(
              width: _sideWidth,
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [tempo, const SizedBox(height: 16), controls],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
