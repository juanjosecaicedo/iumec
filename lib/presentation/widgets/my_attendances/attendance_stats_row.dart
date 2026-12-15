import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/my_attendances_provider.dart';

/// The member's totals in ink: streak, total, services and events. A row of
/// four on phones, a 2×2 grid ([grid]) in the side column of wide layouts.
class AttendanceStatsRow extends StatelessWidget {
  final bool grid;
  const AttendanceStatsRow({super.key, this.grid = false});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<MyAttendancesProvider>().summary;
    if (s == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final items = [
      ('${s.streakWeeks} ${context.tr('sem')}', context.tr('Racha')),
      ('${s.totalAttendances}', context.tr('Total')),
      ('${s.totalServices}', context.tr('Cultos')),
      ('${s.totalEvents}', context.tr('Eventos')),
    ];

    Widget stat((String, String) item, {bool boxed = false}) => Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: boxed ? 14 : 4),
          decoration: boxed
              ? BoxDecoration(
                  border: Border.all(color: cs.outlineVariant),
                  borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
                )
              : null,
          child: Column(
            crossAxisAlignment: boxed ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Text(item.$1, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 2),
              Text(item.$2, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ],
          ),
        );

    if (grid) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2,
        children: [for (final i in items) stat(i, boxed: true)],
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Row(children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(height: 36, child: VerticalDivider(width: 1, color: cs.outlineVariant)),
          Expanded(child: stat(items[i])),
        ],
      ]),
    );
  }
}
