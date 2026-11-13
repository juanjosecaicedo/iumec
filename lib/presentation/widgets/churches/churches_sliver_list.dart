import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church.dart';
import 'church_card.dart';

class ChurchesSliverList extends StatelessWidget {
  final List<Church> churches;
  final double margin;

  const ChurchesSliverList({
    super.key,
    required this.churches,
    required this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      sliver: SliverList.separated(
        itemCount: churches.length,
        separatorBuilder: (_, _) =>
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        itemBuilder: (_, i) => ChurchCard(church: churches[i]),
      ),
    );
  }
}
