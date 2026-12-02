import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_availability.dart';
import '../common/worship_avatar.dart';
import '../common/worship_badge.dart';
import 'worship_candidate.dart';

class WorshipPersonTile extends StatelessWidget {
  final WorshipCandidate candidate;
  final bool selected;
  final VoidCallback? onTap;

  const WorshipPersonTile({
    super.key,
    required this.candidate,
    this.selected = false,
    this.onTap,
  });

  WorshipTone get _tone => switch (candidate.status) {
    WorshipAvailabilityStatus.available => WorshipTone.positive,
    WorshipAvailabilityStatus.unavailable => WorshipTone.negative,
    WorshipAvailabilityStatus.busy => WorshipTone.neutral,
  };

  String _label(BuildContext context) {
    switch (candidate.status) {
      case WorshipAvailabilityStatus.available:
        return context.tr('Disponible');
      case WorshipAvailabilityStatus.unavailable:
        return context.tr('No disponible');
      case WorshipAvailabilityStatus.busy:
        final at = candidate.availability?.startsAt;
        return '${context.tr('Ocupado')}'
            '${at == null ? '' : ' ${DateFormat('HH:mm').format(at)}'}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dimmed = candidate.status == WorshipAvailabilityStatus.unavailable;
    return InkWell(
      onTap: onTap,
      child: Container(
        color: selected || dimmed ? cs.surfaceContainerLow : null,
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Opacity(
              opacity: dimmed ? 0.6 : 1,
              child: WorshipAvatar(candidate.name),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Opacity(
                opacity: dimmed ? 0.6 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      candidate.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      candidate.groupName,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            WorshipBadge(_label(context), tone: _tone),
          ],
        ),
      ),
    );
  }
}
