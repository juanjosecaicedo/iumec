import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

class DailyVerseHomeLoadingCard extends StatelessWidget {
  const DailyVerseHomeLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget bar(double w, double h, double r) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(r)),
        );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(120, 20, 999),
          const SizedBox(height: 14),
          bar(double.infinity, 16, 8),
          const SizedBox(height: 8),
          bar(220, 16, 8),
        ],
      ),
    );
  }
}

class DailyVerseHomeStatusCard extends StatelessWidget {
  final String subtitle;
  final bool isError;
  final VoidCallback? onRetry;

  const DailyVerseHomeStatusCard({super.key, required this.subtitle, this.isError = false, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isError ? cs.errorContainer : cs.surfaceContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(LucideIcons.bookOpen, color: isError ? cs.error : cs.onSurface, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Versículo del día'),
                  style: tt.labelMedium!.copyWith(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: tt.bodySmall!.copyWith(color: cs.onSurfaceVariant, fontSize: 11)),
              ],
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(
                context.tr('Reintentar'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: cs.onSurface),
              ),
            ),
        ],
      ),
    );
  }
}
