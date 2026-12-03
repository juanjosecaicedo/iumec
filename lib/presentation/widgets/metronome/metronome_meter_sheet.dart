import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/metronome_settings.dart';
import '../../providers/metronome_provider.dart';
import 'metronome_choice_grid.dart';

Future<void> showMetronomeMeterSheet(BuildContext context, MetronomeProvider p) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: p,
        child: const MetronomeMeterSheet(),
      ),
    );

/// Beats per bar, subdivision and time signature.
class MetronomeMeterSheet extends StatelessWidget {
  const MetronomeMeterSheet({super.key});

  static const _subdivisions = {1: '♩', 2: '♫', 3: '3', 4: '♬'};

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MetronomeProvider>();
    final s = p.settings;
    final title = Theme.of(context).textTheme.titleSmall;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${context.tr('Pulsaciones')}: ${s.beats}', style: title),
            Slider(
              value: s.beats.toDouble(),
              min: 1,
              max: MetronomeSettings.maxBeats.toDouble(),
              divisions: MetronomeSettings.maxBeats - 1,
              onChanged: (v) => p.setBeats(v.round()),
            ),
            Text(context.tr('Subdivisiones'), style: title),
            const SizedBox(height: 8),
            MetronomeChoiceGrid<int>(
              values: _subdivisions.keys.toList(),
              selected: s.subdivision,
              label: (v) => _subdivisions[v]!,
              columns: 4,
              onSelected: p.setSubdivision,
            ),
            const SizedBox(height: 16),
            Text(context.tr('Compás'), style: title),
            const SizedBox(height: 8),
            MetronomeChoiceGrid<String>(
              values: MetronomeSettings.meters,
              selected: s.meter,
              label: (v) => v,
              columns: 4,
              onSelected: p.setMeter,
            ),
          ],
        ),
      ),
    );
  }
}
