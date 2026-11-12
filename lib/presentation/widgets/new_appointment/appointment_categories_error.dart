import 'package:flutter/material.dart';
import '../../../design_system.dart';

class AppointmentCategoriesError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AppointmentCategoriesError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: LuminaFaithDesignSystem.secondary,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: LuminaFaithDesignSystem.bodyMd,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            OutlinedButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}
