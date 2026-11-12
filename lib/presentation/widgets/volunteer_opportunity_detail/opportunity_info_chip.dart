import 'package:flutter/material.dart';
import '../../../design_system.dart';

class OpportunityInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const OpportunityInfoChip({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLow,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: LuminaFaithDesignSystem.secondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: LuminaFaithDesignSystem.bodySm.copyWith(
              color: LuminaFaithDesignSystem.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
