import 'package:flutter/material.dart';
import '../../../design_system.dart';

class PendingAttendanceErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const PendingAttendanceErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 40,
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
    );
  }
}
