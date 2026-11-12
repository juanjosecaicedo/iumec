import 'package:flutter/material.dart';
import '../../../design_system.dart';

class MemberListErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const MemberListErrorView({
    super.key,
    required this.error,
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
                color: LuminaFaithDesignSystem.secondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_outlined,
                size: 32,
                color: LuminaFaithDesignSystem.secondary,
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            Text(
              error,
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
