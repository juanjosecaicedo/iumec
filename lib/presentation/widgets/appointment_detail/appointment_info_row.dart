import 'package:flutter/material.dart';
import '../../../core/utils/color_utils.dart';
import '../../../design_system.dart';

class AppointmentInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final String? dotColor;
  final Widget? valueWidget;

  const AppointmentInfoRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.dotColor,
    this.valueWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: LuminaFaithDesignSystem.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                LuminaFaithDesignSystem.radiusSm,
              ),
            ),
            child: Icon(
              icon,
              size: 15,
              color: LuminaFaithDesignSystem.secondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                  ),
                ),
                const SizedBox(height: 2),
                if (valueWidget != null)
                  valueWidget!
                else
                  Row(
                    children: [
                      if (dotColor != null)
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: parseHexColor(dotColor),
                            shape: BoxShape.circle,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          value ?? '—',
                          style: LuminaFaithDesignSystem.bodyMd.copyWith(
                            color: LuminaFaithDesignSystem.onBackground,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

