import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/prayer_request.dart';
import 'prayer_church_label.dart';
import 'prayer_status_badge.dart';

class PrayerCardHeader extends StatelessWidget {
  final PrayerRequest request;
  final bool isMineTab;

  const PrayerCardHeader({
    super.key,
    required this.request,
    required this.isMineTab,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final author = request.isAnonymous
        ? context.tr('Anónimo')
        : (request.authorName ?? context.tr('Miembro de la iglesia'));
    final dateText = request.createdAt != null
        ? DateFormat.yMMMd(Localizations.localeOf(context).languageCode)
            .format(request.createdAt!.toLocal())
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              request.isAnonymous
                  ? Icons.visibility_off_outlined
                  : Icons.person_outline,
              size: 16,
              color: cs.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                dateText.isNotEmpty ? '$author • $dateText' : author,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            PrayerStatusBadge(request: request),
          ],
        ),
        if (!isMineTab) PrayerChurchLabel(request: request),
        if (isMineTab && request.isPastoralOnly) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.lock_outline, size: 13, color: cs.onSurfaceVariant),
              const SizedBox(width: 4),
              Text(
                context.tr('Solo Equipo Pastoral'),
                style: TextStyle(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
