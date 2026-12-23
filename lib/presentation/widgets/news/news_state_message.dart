import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// Empty feed or an error, with a button to try again.
class NewsStateMessage extends StatelessWidget {
  final String title;
  final String? detail;
  final IconData icon;
  final VoidCallback onRetry;

  const NewsStateMessage({
    super.key,
    required this.title,
    this.detail,
    this.icon = LucideIcons.newspaper,
    required this.onRetry,
  });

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
            Icon(icon, size: 44, color: cs.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: LuminaFaithDesignSystem.titleText(20),
            ),
            if (text != null) ...[
              const SizedBox(height: 6),
              Text(text, textAlign: TextAlign.center, style: LuminaFaithDesignSystem.interText(15, color: cs.onSurfaceVariant)),
            ],
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(context.tr('Reintentar'))),
          ],
        ),
      ),
    );
  }
}
