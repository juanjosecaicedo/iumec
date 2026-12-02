import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_chart_provider.dart';
import 'chart_capo_stepper.dart';
import 'chart_key_selector.dart';
import 'chart_setting_label.dart';
import 'chart_team_key_tile.dart';

/// "Tono y capo": the team key (song editors), then my own key and capo, which
/// change only my view and are saved per song.
Future<void> showChartKeyCapoSheet(
  BuildContext context,
  WorshipChartProvider provider,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => ChangeNotifierProvider.value(
    value: provider,
    child: ChartKeyCapoSheet(canEdit: canEditChartSong(provider)),
  ),
);

class ChartKeyCapoSheet extends StatelessWidget {
  final bool canEdit;

  const ChartKeyCapoSheet({super.key, this.canEdit = false});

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
            Text(
              context.tr('Tono y capo'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (p.actionError != null)
              Text(context.tr(p.actionError!), style: TextStyle(color: cs.error)),
            if (canEdit) ChartTeamKeyTile(provider: p),
            const SizedBox(height: 18),
            ChartSettingLabel(
              context.tr('Mi tono'),
              hint: '${context.tr('Equipo')}: ${c.defaultKey}',
            ),
            ChartKeySelector(
              defaultKey: c.defaultKey,
              selected: c.soundingKey,
              onSelected: p.setKey,
            ),
            const SizedBox(height: 18),
            ChartSettingLabel(
              context.tr('Mi capo'),
              hint: context.tr('Solo tu vista · sin conexión'),
            ),
            ChartCapoStepper(chart: c, onChanged: p.setCapo),
            const SizedBox(height: 12),
            Text(
              context.tr(
                'Tu tono y tu capo se guardan por canción y no cambian lo que ve el equipo.',
              ),
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
