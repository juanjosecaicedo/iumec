import 'package:flutter/material.dart';
import '../../../design_system.dart';

class OpportunityDetailErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const OpportunityDetailErrorView({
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
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: LuminaFaithDesignSystem.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                size: 32,
                color: LuminaFaithDesignSystem.error,
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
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
