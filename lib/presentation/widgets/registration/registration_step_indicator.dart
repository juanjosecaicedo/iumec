import 'package:flutter/material.dart';
import '../../../design_system.dart';

class RegistrationStepIndicator extends StatelessWidget {
  final int currentStep;

  const RegistrationStepIndicator({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    const steps = ['Datos Personales', 'Contacto y Sede', 'Fe y Bautismo'];
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLow,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Paso ${currentStep + 1} de 3: ${steps[currentStep]}',
                style: LuminaFaithDesignSystem.labelMd.copyWith(
                  color: LuminaFaithDesignSystem.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                '${((currentStep + 1) / 3 * 100).round()}%',
                style: LuminaFaithDesignSystem.bodySm.copyWith(
                  fontWeight: FontWeight.w700,
                  color: LuminaFaithDesignSystem.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (currentStep + 1) / 3,
              backgroundColor: Colors.black.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation<Color>(
                LuminaFaithDesignSystem.primaryContainer,
              ),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
