import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

import '../../../core/l10n/app_strings.dart';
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
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: LuminaFaithDesignSystem.error,
                ),
              ),
            ),
            TextButton(onPressed: onRetry, child: Text(context.tr('Reintentar'))),
          ],
        ),
      );
    }

    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            context.tr('Has visto todas las iglesias'),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
