import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/church.dart';
import '../../screens/church/church_detail_screen.dart';
import 'church_card_footer.dart';
import 'church_card_header.dart';
import 'church_card_services.dart';

class ChurchCard extends StatelessWidget {
  final Church church;
  const ChurchCard({super.key, required this.church});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChurchDetailScreen(church: church)),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChurchCardHeader(church: church),
            const SizedBox(height: 12),
            ChurchCardServices(services: church.services),
            const SizedBox(height: 12),
            Divider(height: 1, color: cs.outlineVariant),
            const SizedBox(height: 10),
            ChurchCardFooter(church: church),
          ],
        ),
      ),
    );
  }
}
