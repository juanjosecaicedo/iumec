import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_chart_provider.dart';
import 'chart_reading_settings.dart';
import 'chart_settings_header.dart';

Future<void> showChartSettingsSheet(
  BuildContext context,
  WorshipChartProvider provider,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => ChangeNotifierProvider.value(
      value: provider,
      child: const ChartSettingsSheet(),
    ),
  );
}

/// "Mi partitura": personal reading settings, applied (and saved) as they
/// change. Key and capo have their own sheet (chart_key_capo_sheet.dart).
class ChartSettingsSheet extends StatelessWidget {
  const ChartSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipChartProvider>();
    final c = p.chart;
    if (c == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChartSettingsHeader(provider: p),
            if (p.actionError != null)
              Text(
                context.tr(p.actionError!),
                style: TextStyle(color: cs.error),
              ),
            const SizedBox(height: 18),
            ChartReadingSettings(provider: p),
            const SizedBox(height: 18),
            Text(
              context.tr(
                'Estos ajustes son solo tuyos: no cambian la canción para el equipo.',
              ),
              style: TextStyle(
                fontSize: 12,
                height: 16 / 12,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
