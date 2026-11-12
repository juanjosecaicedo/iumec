import 'package:flutter/material.dart';
import '../../../design_system.dart';

class EnrollmentSkillChips extends StatelessWidget {
  final List<String> skills;
  const EnrollmentSkillChips({super.key, required this.skills});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: skills
          .map(
            (s) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: LuminaFaithDesignSystem.surfaceContainerLow,
                borderRadius: BorderRadius.circular(
                  LuminaFaithDesignSystem.radiusFull,
                ),
              ),
              child: Text(
                s,
                style: LuminaFaithDesignSystem.bodySm.copyWith(
                  fontSize: 11,
                  color: LuminaFaithDesignSystem.secondary,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
