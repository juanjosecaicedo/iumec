import 'package:flutter/material.dart';
import '../../design_system.dart';

/// Floating pill-shaped bottom navigation bar with a raised center button
/// for "Inicio" (Home), matching the app's brand design reference.
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const double _barHeight = 64;
  static const double _centerButtonSize = 60;
  static const double _stackHeight = 94;

  @override
  Widget build(BuildContext context) {
    final isHomeSelected = currentIndex == 0;
    final systemNavInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + systemNavInset),
      child: SizedBox(
        height: _stackHeight,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: _barHeight,
              decoration: BoxDecoration(
                color: LuminaFaithDesignSystem.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(
                  LuminaFaithDesignSystem.radiusFull,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _NavIcon(
                          index: 1,
                          currentIndex: currentIndex,
                          icon: Icons.home_work_outlined,
                          activeIcon: Icons.home_work,
                          label: 'Iglesias',
                          onTap: onTap,
                        ),
                        _NavIcon(
                          index: 2,
                          currentIndex: currentIndex,
                          icon: Icons.person_outline,
                          activeIcon: Icons.person,
                          label: 'Registro',
                          onTap: onTap,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: _centerButtonSize),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _NavIcon(
                          index: 3,
                          currentIndex: currentIndex,
                          icon: Icons.calendar_month_outlined,
                          activeIcon: Icons.calendar_month,
                          label: 'Mis Citas',
                          onTap: onTap,
                        ),
                        _NavIcon(
                          index: 4,
                          currentIndex: currentIndex,
                          icon: Icons.event_available_outlined,
                          activeIcon: Icons.event_available,
                          label: 'Asistencia',
                          onTap: onTap,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 15,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: 'Inicio',
                    button: true,
                    selected: isHomeSelected,
                    child: GestureDetector(
                      onTap: () => onTap(0),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: _centerButtonSize,
                        height: _centerButtonSize,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: LuminaFaithDesignSystem.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                LuminaFaithDesignSystem.surfaceContainerLowest,
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: LuminaFaithDesignSystem.primary.withValues(
                                alpha: 0.35,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.home_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedOpacity(
                    opacity: isHomeSelected ? 1 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: const _Dot(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final int index;
  final int currentIndex;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final ValueChanged<int> onTap;

  const _NavIcon({
    required this.index,
    required this.currentIndex,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;
    return Semantics(
      label: label,
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                size: 24,
                color: isSelected
                    ? LuminaFaithDesignSystem.primary
                    : LuminaFaithDesignSystem.secondary.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 4),
              AnimatedOpacity(
                opacity: isSelected ? 1 : 0,
                duration: const Duration(milliseconds: 150),
                child: const _Dot(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: const BoxDecoration(
        color: LuminaFaithDesignSystem.primary,
        shape: BoxShape.circle,
      ),
    );
  }
}
