import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church_directory_entry.dart';
import '../../screens/church/church_detail_screen.dart';
import 'church_card_footer.dart';
import 'church_card_header.dart';
import 'church_next_service_line.dart';
import 'service_exception_banner_widget.dart';

/// A church in the list: who and where, when it meets next, and the two
/// actions. Tapping the card opens the church.
class ChurchCard extends StatelessWidget {
  final ChurchDirectoryEntry entry;
  const ChurchCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg);
    final exception = entry.church.services
        .where((s) => s.hasUpcomingException)
        .firstOrNull
        ?.nextException;

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: () => ChurchDetailScreen.open(context, entry),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ChurchCardHeader(entry: entry),
              const SizedBox(height: 12),
              ChurchNextServiceLine(entry: entry),
              if (exception != null) ServiceExceptionBannerWidget(exception: exception),
              const SizedBox(height: 12),
              Divider(height: 1, color: cs.outlineVariant),
              const SizedBox(height: 12),
              ChurchCardFooter(entry: entry),
            ],
          ),
        ),
      ),
    );
  }
}
