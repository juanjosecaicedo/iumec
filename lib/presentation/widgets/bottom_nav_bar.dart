import 'package:flutter/material.dart';
import '../../design_system.dart';

/// Floating pill-shaped bottom navigation bar with a raised center action button
/// for "Registro" (Member Registration) and clean access to Inicio, Iglesias,
/// Citas, and Asistencia.
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const double _barHeight = 64;
  static const double _centerButtonSize = 58;
  static const double _stackHeight = 90;

  @override
  Widget build(BuildContext context) {
    final isCenterSelected = currentIndex == 2;
    final systemNavInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 12 + systemNavInset),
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
                  LuminaFaithDesignSystem.radiusLg,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: LuminaFaithDesignSystem.cardBorderColor.withValues(
                    alpha: 0.7,
                  ),
                ),
              ),
              child: Row(
                children: [
                  // Left side items: Inicio (0) & Iglesias (1)
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _NavIcon(
                          index: 0,
                          currentIndex: currentIndex,
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                          label: 'Inicio',
                          onTap: onTap,
                        ),
                        _NavIcon(
                          index: 1,
                          currentIndex: currentIndex,
                          icon: Icons.home_work_outlined,
                          activeIcon: Icons.home_work,
                          label: 'Sedes',
                          onTap: onTap,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: _centerButtonSize),
                  // Right side items: Citas (3) & Asistencia (4)
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _NavIcon(
                          index: 3,
                          currentIndex: currentIndex,
                          icon: Icons.calendar_month_outlined,
                          activeIcon: Icons.calendar_month,
                          label: 'Citas',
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
            // Raised Center Button: Registro (2)
            Positioned(
              top: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: 'Registro',
                    button: true,
                    selected: isCenterSelected,
                    child: GestureDetector(
                      onTap: () => onTap(2),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: _centerButtonSize,
                        height: _centerButtonSize,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              LuminaFaithDesignSystem.primary,
                              LuminaFaithDesignSystem.primaryContainer,
                            ],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                LuminaFaithDesignSystem.surfaceContainerLowest,
                            width: 3.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: LuminaFaithDesignSystem.primary.withValues(
                                alpha: 0.35,
                              ),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person_add_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  AnimatedOpacity(
                    opacity: isCenterSelected ? 1 : 0,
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
          width: 52,
          height: 52,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                size: 23,
                color: isSelected
                    ? LuminaFaithDesignSystem.primary
                    : LuminaFaithDesignSystem.secondary.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 2),
              ExcludeSemantics(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? LuminaFaithDesignSystem.primary
                        : LuminaFaithDesignSystem.secondary.withValues(
                            alpha: 0.8,
                          ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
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
      width: 4,
      height: 4,
      decoration: const BoxDecoration(
        color: LuminaFaithDesignSystem.primary,
        shape: BoxShape.circle,
      ),
    );
  }
}
