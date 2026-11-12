import 'package:flutter/material.dart';
import '../../../design_system.dart';

class RegistrationSuccessCard extends StatelessWidget {
  final String fullName;
  final String email;
  final VoidCallback onReset;

  const RegistrationSuccessCard({
    super.key,
    required this.fullName,
    required this.email,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Padding(
        padding: EdgeInsets.all(
          LuminaFaithDesignSystem.getCardPadding(context),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: LuminaFaithDesignSystem.primaryContainer,
              size: 72,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            Text(
              '¡Registro Exitoso!',
              style: LuminaFaithDesignSystem.headlineMd.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            Text(
              'Gracias, $fullName. Tus datos han sido registrados en el sistema de la congregación IUMEC. '
              'Te hemos enviado una confirmación a $email.',
              style: LuminaFaithDesignSystem.bodyMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LuminaFaithDesignSystem.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    LuminaFaithDesignSystem.radiusDefault,
                  ),
                ),
              ),
              onPressed: onReset,
              child: const Text('Registrar a otra persona'),
            ),
          ],
        ),
      ),
    );
  }
}
