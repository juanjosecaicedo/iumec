import 'package:flutter/material.dart';
import '../../design_system.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF3F4F5),
        border: Border(top: BorderSide(color: Color(0xFFE0E0E0), width: 1.0)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            index: 0,
            currentIndex: currentIndex,
            activeIcon: Icons.home,
            inactiveIcon: Icons.home_outlined,
            label: 'Inicio',
            onTap: onTap,
          ),
          _NavItem(
            index: 1,
            currentIndex: currentIndex,
            activeIcon: Icons.add_home_work,
            inactiveIcon: Icons.add_home_work_outlined,
            label: 'Iglesias',
            onTap: onTap,
          ),
          _NavItem(
            index: 2,
            currentIndex: currentIndex,
            activeIcon: Icons.person,
            inactiveIcon: Icons.person_outline,
            label: 'Registro',
            onTap: onTap,
          ),
          _NavItem(
            index: 3,
            currentIndex: currentIndex,
            activeIcon: Icons.calendar_month,
            inactiveIcon: Icons.calendar_month_outlined,
            label: 'Mis Citas',
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final IconData? activeIcon;
  final IconData? inactiveIcon;
  final Widget? iconWidget;
  final String label;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.index,
    required this.currentIndex,
    this.activeIcon,
    this.inactiveIcon,
    this.iconWidget,
    required this.label,
    required this.onTap,
  }) : assert(
         iconWidget != null || (activeIcon != null && inactiveIcon != null),
       );

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;
    final icon = iconWidget != null
        ? Opacity(opacity: isSelected ? 1.0 : 0.5, child: iconWidget)
        : Icon(
            isSelected ? activeIcon : inactiveIcon,
            color: isSelected
                ? const Color(0xFF082100)
                : LuminaFaithDesignSystem.secondary,
            size: 22,
          );
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isSelected
              ? LuminaFaithDesignSystem.primaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(
            LuminaFaithDesignSystem.radiusDefault,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? const Color(0xFF082100)
                    : LuminaFaithDesignSystem.secondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 11.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
