import 'package:flutter/material.dart';
import '../../../design_system.dart';

class ChurchesLoadMoreIndicator extends StatelessWidget {
  final bool isLoadingMore;
  final String? error;
  final bool hasMore;
  final VoidCallback onRetry;

  const ChurchesLoadMoreIndicator({
    super.key,
    required this.isLoadingMore,
    required this.error,
    required this.hasMore,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: LuminaFaithDesignSystem.error,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                error!,
                style: LuminaFaithDesignSystem.bodySm.copyWith(
                  color: LuminaFaithDesignSystem.error,
                ),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      );
    }

    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'Has visto todas las iglesias',
            style: LuminaFaithDesignSystem.bodySm.copyWith(
              color: LuminaFaithDesignSystem.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
