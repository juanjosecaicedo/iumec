import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_ability.dart';
import '../../../providers/worship_access_provider.dart';
import '../../../providers/worship_chart_provider.dart';
import 'chart_capo_stepper.dart';
import 'chart_key_selector.dart';
import 'chart_reading_settings.dart';
import 'chart_setting_label.dart';
import 'chart_settings_header.dart';
import 'chart_team_key_tile.dart';

/// Song editors of the owning church may change the key for everyone.
bool _canChangeTeamKey(WorshipChartProvider provider) =>
    provider.isOwn &&
    sl.isRegistered<WorshipAccessProvider>() &&
    sl<WorshipAccessProvider>().can(WorshipAbility.manageSongs);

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
      child: ChartSettingsSheet(canChangeTeamKey: _canChangeTeamKey(provider)),
    ),
  );
}

/// "Mi partitura": personal settings, applied (and saved) as they change.
class ChartSettingsSheet extends StatelessWidget {
  final bool canChangeTeamKey;

  const ChartSettingsSheet({super.key, this.canChangeTeamKey = false});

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
            ChartSettingLabel(
              context.tr('Tono'),
              hint: '${context.tr('Original')}: ${c.defaultKey}',
            ),
            ChartKeySelector(
              defaultKey: c.defaultKey,
              selected: c.soundingKey,
              onSelected: p.setKey,
            ),
            const SizedBox(height: 18),
            ChartSettingLabel(
              context.tr('Capo'),
              hint: context.tr('Independiente del tono'),
            ),
            ChartCapoStepper(chart: c, onChanged: p.setCapo),
            const SizedBox(height: 18),
            ChartReadingSettings(provider: p),
            if (canChangeTeamKey) ChartTeamKeyTile(provider: p),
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
