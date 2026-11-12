import 'package:flutter/material.dart';
import '../../../design_system.dart';

class AppointmentPickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool hasValue;
  final bool loadingSlots;

  const AppointmentPickerTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.hasValue = false,
    this.loadingSlots = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: LuminaFaithDesignSystem.surfaceContainerLow,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: hasValue
                  ? LuminaFaithDesignSystem.primary
                  : LuminaFaithDesignSystem.secondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: LuminaFaithDesignSystem.bodyMd.copyWith(
                  color: hasValue
                      ? LuminaFaithDesignSystem.onBackground
                      : LuminaFaithDesignSystem.secondary,
                ),
              ),
            ),
            if (loadingSlots)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              const Icon(
                Icons.chevron_right,
                color: LuminaFaithDesignSystem.secondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
