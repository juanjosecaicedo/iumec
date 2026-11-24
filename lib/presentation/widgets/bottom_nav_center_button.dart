import 'package:material_ui/material_ui.dart';

/// Center "Registro" action of [BottomNavBar]: a solid ink circle (black in
/// light mode, white in dark mode) with an inverted icon. No colored glow.
class BottomNavCenterButton extends StatelessWidget {
  final bool isSelected;
  final String label;
  final VoidCallback onTap;

  const BottomNavCenterButton({
    super.key,
    required this.isSelected,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Expanded(
      child: Center(
        child: Semantics(
          label: label,
          button: true,
          selected: isSelected,
          child: Material(
            color: cs.onSurface,
            shape: CircleBorder(
              side: isSelected
                  ? BorderSide(color: cs.primary, width: 2.5)
                  : BorderSide.none,
            ),
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 52,
                height: 52,
                child: Icon(
                  Icons.person_add_rounded,
                  color: cs.surface,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
