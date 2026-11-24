import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/l10n/app_strings.dart';

class MyDailyVersesEmpty extends StatelessWidget {
  final String? error;

  const MyDailyVersesEmpty({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: cs.surfaceContainer,
            child: Icon(LucideIcons.bookOpen, color: cs.onSurface),
          ),
          const SizedBox(height: 12),
          Text(
            error ?? context.tr('Aún no tienes versículos en esta lista.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
