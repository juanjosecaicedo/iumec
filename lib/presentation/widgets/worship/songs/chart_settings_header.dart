import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_chart_provider.dart';

/// "Mi partitura" title with the gray "Restablecer" button on the right.
class ChartSettingsHeader extends StatelessWidget {
  final WorshipChartProvider provider;

  const ChartSettingsHeader({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            context.tr('Mi partitura'),
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        if (provider.saving)
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        TextButton(
          onPressed: provider.saving ? null : provider.resetSong,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            foregroundColor: cs.onSurfaceVariant,
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: Text(context.tr('Restablecer')),
        ),
      ],
    );
  }
}
