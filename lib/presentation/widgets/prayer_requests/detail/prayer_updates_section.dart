import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/prayer_request_update.dart';
import 'prayer_section_title.dart';

/// The author's follow-ups as a timeline, newest first.
class PrayerUpdatesSection extends StatelessWidget {
  final List<PrayerRequestUpdate> updates;
  const PrayerUpdatesSection({super.key, required this.updates});

  @override
  Widget build(BuildContext context) {
    if (updates.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final format = DateFormat.MMMd(Localizations.localeOf(context).languageCode).add_jm();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PrayerSectionTitle(context.tr('Actualizaciones')),
        for (var i = 0; i < updates.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 5),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: i == 0 ? cs.onSurface : cs.outline,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (i < updates.length - 1) Expanded(child: Container(width: 2, color: cs.outlineVariant)),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (updates[i].createdAt != null)
                          Text(format.format(updates[i].createdAt!.toLocal()),
                              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                        const SizedBox(height: 2),
                        Text(updates[i].body, style: const TextStyle(fontSize: 14, height: 1.45)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
