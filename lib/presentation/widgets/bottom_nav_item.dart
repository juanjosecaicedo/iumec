import 'package:material_ui/material_ui.dart';

/// Single tab of [BottomNavBar]: an icon only, as in Instagram. Inactive:
/// outline icon in the text color. Active: filled icon in the primary green
/// over a soft green pill. The name is read by screen readers and shown on a
/// long press or when the mouse rests on it.
class BottomNavItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final ValueChanged<int> onTap;

  /// Draws the icon when no font has it, instead of [icon] and [activeIcon].
  final Widget Function(bool selected, Color color)? glyph;

  /// Shown over the icon when more than zero (messages not read).
  final int badge;

  const BottomNavItem({
    super.key,
    required this.index,
    required this.currentIndex,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.onTap,
    this.badge = 0,
    this.glyph,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;
    final cs = Theme.of(context).colorScheme;
    final color = isSelected ? cs.primary : cs.onSurface;

    return Expanded(
      child: Semantics(
        label: badge > 0 ? '$label, $badge' : label,
        button: true,
        selected: isSelected,
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          // The active pill is a capsule like the bar, 6 px inside it, so its
          // ends follow the same curve (concentric corners).
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            child: InkWell(
              onTap: () => onTap(index),
              customBorder: const StadiumBorder(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                // Centered so the badge wraps the icon, not the whole pill.
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: isSelected ? cs.primaryContainer : Colors.transparent,
                  shape: const StadiumBorder(),
                ),
                child: ExcludeSemantics(
                  child: Badge.count(
                    count: badge,
                    isLabelVisible: badge > 0,
                    child: glyph?.call(isSelected, color) ??
                        Icon(isSelected ? activeIcon : icon, size: 25, color: color),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
