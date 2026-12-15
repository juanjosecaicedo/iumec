import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church_directory_entry.dart';
import 'church_card.dart';

class ChurchesSliverList extends StatelessWidget {
  final List<ChurchDirectoryEntry> entries;
  final double margin;

  const ChurchesSliverList({
    super.key,
    required this.entries,
    required this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      sliver: SliverList.separated(
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => ChurchCard(entry: entries[i]),
      ),
    );
  }
}
