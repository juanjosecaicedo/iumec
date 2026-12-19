import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/prayer_encouragement.dart';
import 'prayer_section_title.dart';

/// Messages of encouragement left on the request.
class PrayerEncouragementsSection extends StatelessWidget {
  final List<PrayerEncouragement> items;
  const PrayerEncouragementsSection({super.key, required this.items});

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).take(2);
    return parts.map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PrayerSectionTitle('${context.tr('Mensajes de ánimo')} · ${items.where((e) => !e.isPending).length}'),
        if (items.isEmpty)
          Text(context.tr('Sé el primero en dejar un mensaje de ánimo.'),
              style: TextStyle(fontSize: 13.5, color: cs.onSurfaceVariant)),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: cs.surfaceContainer,
                  child: Text(_initials(item.authorName ?? '?'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurface)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.authorName ?? context.tr('Miembro de la iglesia'),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(item.body, style: const TextStyle(fontSize: 14, height: 1.4)),
                      if (item.isPending)
                        Text(context.tr('Pendiente de revisión'),
                            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
