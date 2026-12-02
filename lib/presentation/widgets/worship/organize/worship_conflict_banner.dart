import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_conflict.dart';

/// The red notice shown when scheduling someone clashes with their time.
class WorshipConflictBanner extends StatelessWidget {
  final String name;
  final WorshipConflict conflict;

  const WorshipConflictBanner({
    super.key,
    required this.name,
    required this.conflict,
  });

  String _headline(BuildContext c, String first, bool off, String? detail) {
    if (off) return '$first ${c.tr('marcó esta fecha como no disponible')}';
    if (detail == null || detail.isEmpty) {
      return '$first ${c.tr('ya está programado en otro servicio a esa hora')}';
    }
    return '$first ${c.tr('ya está programado en')} «$detail» '
        '${c.tr('a esa hora')}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final first = name.trim().split(' ').first;
    final unavailable = conflict.type == WorshipConflictType.unavailable;
    final detail = conflict.detail;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 22,
            color: cs.onErrorContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: _headline(context, first, unavailable, detail),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text:
                          '\n${unavailable && detail != null && detail.isNotEmpty ? '${context.tr('Motivo')}: $detail. ' : ''}'
                          '${context.tr('Puedes programarla de todos modos.')}',
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: cs.onErrorContainer,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
