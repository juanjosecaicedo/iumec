import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_chart_provider.dart';
import 'chart_key_selector.dart';

/// Picks a new key for everyone and asks to confirm it: it changes the chords
/// the whole team reads.
Future<void> showChartTeamKeyDialog(
  BuildContext context,
  WorshipChartProvider provider,
) async {
  final c = provider.chart;
  if (c == null) return;
  var picked = c.defaultKey;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (inner, setState) => AlertDialog(
        title: Text(context.tr('Cambiar el tono para todo el equipo')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr(
                'Los acordes se transponen para todos. Los capos personales no cambian.',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.maxFinite,
              child: ChartKeySelector(
                defaultKey: c.defaultKey,
                selected: picked,
                onSelected: (k) => setState(() => picked = k),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(inner).pop(false),
            child: Text(context.tr('Cancelar')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(inner).pop(true),
            child: Text(context.tr('Cambiar tono')),
          ),
        ],
      ),
    ),
  );
  if (confirmed == true && picked != c.defaultKey) {
    await provider.changeTeamKey(picked);
  }
}
