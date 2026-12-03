import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/metronome_provider.dart';
import 'metronome_choice_grid.dart';

Future<void> showMetronomePracticeSheet(BuildContext context, MetronomeProvider p) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => ChangeNotifierProvider.value(value: p, child: const MetronomePracticeSheet()),
    );

/// Practice for a set time: the metronome stops by itself when it ends.
class MetronomePracticeSheet extends StatelessWidget {
  const MetronomePracticeSheet({super.key});

  /// Minutes; 0 means no limit.
  static const _minutes = [0, 1, 5, 10, 15, 20, 30, 45, 60];

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MetronomeProvider>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Práctica por tiempo'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              context.tr('El metrónomo se detiene solo al terminar el tiempo.'),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            MetronomeChoiceGrid<int>(
              values: _minutes,
              selected: p.practice?.inMinutes ?? 0,
              label: (m) => m == 0 ? context.tr('Sin límite') : '$m min',
              columns: 3,
              onSelected: (m) {
                p.setPractice(m == 0 ? null : Duration(minutes: m));
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
