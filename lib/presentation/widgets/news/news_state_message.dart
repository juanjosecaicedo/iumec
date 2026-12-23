import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/l10n/app_strings.dart';

/// Empty feed or an error, with a button to try again.
class NewsStateMessage extends StatelessWidget {
  final String title;
  final String? detail;
  final VoidCallback onRetry;

  const NewsStateMessage({super.key, required this.title, this.detail, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = detail;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.newspaper, size: 40, color: cs.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            if (text != null) ...[
              const SizedBox(height: 6),
              Text(text, textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant)),
            ],
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(context.tr('Reintentar'))),
          ],
        ),
      ),
    );
  }
}
