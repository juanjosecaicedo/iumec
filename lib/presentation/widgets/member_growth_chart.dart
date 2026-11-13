import 'package:material_ui/material_ui.dart';
import '../../design_system.dart';
import '../../domain/entities/member_statistics.dart';

class MemberGrowthChart extends StatelessWidget {
  final List<MemberGrowthPoint> data;
  const MemberGrowthChart({super.key, required this.data});

  static const double _barMaxHeight = 110;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    final maxNewMembers = data
        .map((d) => d.newMembers)
        .fold<int>(0, (a, b) => a > b ? a : b);
    final safeMax = maxNewMembers == 0 ? 1 : maxNewMembers;

    return SizedBox(
      height: _barMaxHeight + 44,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((point) {
          final isPeak = maxNewMembers > 0 && point.newMembers == maxNewMembers;
          final heightFactor = point.newMembers == 0
              ? 0.04
              : (point.newMembers / safeMax).clamp(0.08, 1.0);
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    point.newMembers.toString(),
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isPeak
                          ? LuminaFaithDesignSystem.primary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: _barMaxHeight * heightFactor,
                    decoration: BoxDecoration(
                      color: point.newMembers == 0
                          ? const Color(0xFFE2E8F0)
                          : (isPeak
                                ? LuminaFaithDesignSystem.primary
                                : LuminaFaithDesignSystem.primaryContainer),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(LuminaFaithDesignSystem.radiusSm),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _shortMonth(point.month),
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _shortMonth(String month) =>
      month.length > 3 ? month.substring(0, 3) : month;
}
