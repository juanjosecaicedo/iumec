import 'package:material_ui/material_ui.dart';
import '../engagement/story_glass_surface.dart';

/// Round glass button of the wide story viewer (previous, next, close).
/// Shown dimmed and inactive when [onTap] is null.
class StoryNavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const StoryNavButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: tooltip,
        excludeSemantics: true,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: onTap == null ? 0.35 : 1,
          child: InkResponse(
            onTap: onTap,
            radius: 28,
            child: StoryGlassSurface(
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(icon, color: Colors.white, size: 22),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
