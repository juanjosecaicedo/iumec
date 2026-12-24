import 'package:material_ui/material_ui.dart';

/// Single tab of [BottomNavBar]. Inactive: outline icon in the text color.
/// Active: filled icon and label in the primary green over a soft green pill.
class BottomNavItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final ValueChanged<int> onTap;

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
        child: InkResponse(
          onTap: () => onTap(index),
          radius: 32,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 56,
                height: 30,
                // Centered so the badge wraps the icon, not the whole pill.
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? cs.primaryContainer : Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ExcludeSemantics(child: Badge.count(
                  count: badge,
                  isLabelVisible: badge > 0,
                  child: Icon(isSelected ? activeIcon : icon, size: 23, color: color),
                )),
              ),
              const SizedBox(height: 4),
              ExcludeSemantics(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
