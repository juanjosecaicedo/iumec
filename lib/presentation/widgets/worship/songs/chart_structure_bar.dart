import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/section_abbr.dart';
import 'chart_part_badge.dart';
import 'chart_parts.dart';

/// The song's parts as round badges in playing order. A tap jumps to the part;
/// the one being read is green.
class ChartStructureBar extends StatelessWidget {
  final List<(String, int)> parts;
  final ChartParts tracker;

  const ChartStructureBar({super.key, required this.parts, required this.tracker});

  @override
  Widget build(BuildContext context) {
    if (parts.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Container(
      height: 60,
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outlineVariant))),
      child: ValueListenableBuilder<int?>(
        valueListenable: tracker.active,
        builder: (context, active, _) => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: parts.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, i) {
            final (name, repeat) = parts[i];
            final on = active == i;
            return Semantics(
              button: true,
              selected: on,
              label: repeat > 1 ? '${context.tr(name)} ×$repeat' : context.tr(name),
              child: InkResponse(
                onTap: () => tracker.jump(i),
                radius: 22,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ChartPartBadge(
                      label: sectionAbbr(name),
                      color: on ? cs.primary : cs.outlineVariant,
                      ink: on ? cs.primary : cs.onSurface,
                      fill: on ? cs.primaryContainer : null,
                    ),
                    if (repeat > 1)
                      Positioned(top: -6, right: -8, child: ChartRepeatTag(repeat: repeat)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
