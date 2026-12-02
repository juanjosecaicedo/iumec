import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_song_chart.dart';
import '../../../providers/worship_chart_provider.dart';
import 'chart_autoscroller.dart';
import 'chart_bar_control.dart';
import 'chart_key_capo_sheet.dart';

/// Tono / Capo / Cifrado / Vista summary (tap opens the settings) and the
/// autoscroll button.
class ChartBottomBar extends StatelessWidget {
  final WorshipSongChart chart;
  final ChartAutoScroller scroller;
  final VoidCallback onSettings;

  const ChartBottomBar({
    super.key,
    required this.chart,
    required this.scroller,
    required this.onSettings,
  });

  String _notation(BuildContext c) => switch (chart.notation) {
    'numbers' => '123',
    'numerals' => 'I-V',
    _ => 'ABC',
  };

  String _view(BuildContext c) => c.tr(switch (chart.view) {
    'chords' => 'Acordes',
    'lyrics' => 'Letra',
    _ => 'Ambos',
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = {
      'Tono': chart.soundingKey,
      'Capo': '${chart.capo}',
      'Cifrado': _notation(context),
      'Vista': _view(context),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final e in items.entries)
              ChartBarControl(
                label: e.key,
                value: e.value,
                highlighted: e.key == 'Cifrado' && chart.notation != 'american',
                // Tono and Capo open their own sheet; the rest, "Mi partitura".
                onTap: e.key == 'Tono' || e.key == 'Capo'
                    ? () => showChartKeyCapoSheet(
                        context,
                        context.read<WorshipChartProvider>(),
                      )
                    : onSettings,
              ),
            const SizedBox(width: 4),
            ValueListenableBuilder<bool>(
              valueListenable: scroller.running,
              builder: (_, on, _) => IconButton.filled(
                tooltip: context.tr('Autodesplazamiento'),
                onPressed: scroller.toggle,
                style: IconButton.styleFrom(
                  fixedSize: const Size(48, 48),
                  backgroundColor: cs.primaryContainer,
                  foregroundColor: cs.onPrimaryContainer,
                ),
                icon: Icon(on ? Icons.pause : Icons.arrow_downward),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
