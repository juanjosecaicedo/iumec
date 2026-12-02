import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_ability.dart';
import '../../../providers/worship_access_provider.dart';
import '../../../providers/worship_chart_provider.dart';
import 'chart_team_key_dialog.dart';

/// Song editors of the owning church may change the key for everyone and
/// manage the song's files.
bool canEditChartSong(WorshipChartProvider provider) =>
    provider.isOwn &&
    sl.isRegistered<WorshipAccessProvider>() &&
    sl<WorshipAccessProvider>().can(WorshipAbility.manageSongs);

/// For song editors: the key the whole team plays, with a button to change it.
class ChartTeamKeyTile extends StatelessWidget {
  final WorshipChartProvider provider;

  const ChartTeamKeyTile({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final c = provider.chart!;
    final cs = Theme.of(context).colorScheme;
    final original = provider.song?.originalKey;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('Tono del equipo')}: ${c.defaultKey}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  original != null && original != c.defaultKey
                      ? '${context.tr('Original')}: $original'
                      : context.tr('Cambia la canción para todos'),
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: provider.saving
                ? null
                : () => showChartTeamKeyDialog(context, provider),
            child: Text(context.tr('Cambiar')),
          ),
        ],
      ),
    );
  }
}
