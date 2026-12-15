import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/birthday_utils.dart';
import '../../../design_system.dart';
import '../../../domain/entities/member_birthday.dart';

/// Upcoming birthdays grouped by day ("Domingo, 20 de diciembre · en 5 días"),
/// today's first with the cake in green. [selfId] marks the member's own.
class BirthdaysListCard extends StatelessWidget {
  final List<MemberBirthday> birthdays;
  final int? selfId;
  const BirthdaysListCard({super.key, required this.birthdays, this.selfId});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final groups = <DateTime, List<MemberBirthday>>{};
    for (final b in birthdays) {
      groups.putIfAbsent(nextBirthday(b.birthMonth, b.birthDay, today), () => []).add(b);
    }
    final days = groups.keys.toList()..sort();

    String when(DateTime d) {
      final n = d.difference(today).inDays;
      if (n == 0) return context.tr('Hoy');
      if (n == 1) return context.tr('Mañana');
      return '${context.tr('en')} $n ${context.tr('días')}';
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusXl - 4),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(Icons.cake_outlined, color: cs.onSurface),
          const SizedBox(width: 10),
          Expanded(child: Text(context.tr('Cumpleaños'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface))),
          Text(context.tr('Próximos días'), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ]),
        if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(context.tr('No hay cumpleaños en los próximos 10 días.'),
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
          ),
        for (final d in days) ...[
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: Text(
                () { final s = DateFormat.MMMMEEEEd(lang).format(d); return s[0].toUpperCase() + s.substring(1); }(),
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: d == today ? cs.primary : cs.onSurface),
              ),
            ),
            Text(when(d), style: TextStyle(fontSize: 12, color: d == today ? cs.primary : cs.onSurfaceVariant)),
          ]),
          for (final b in groups[d]!)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: d == today ? cs.primaryContainer : cs.surfaceContainer,
                  child: d == today
                      ? Icon(Icons.cake_outlined, size: 18, color: cs.primary)
                      : Text(_initials(b), style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(b.fullName, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface))),
                if (b.id == selfId)
                  Text(context.tr('¡Eres tú!'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.primary)),
              ]),
            ),
        ],
      ]),
    );
  }

  static String _initials(MemberBirthday b) {
    final f = b.firstName.trim(), l = b.lastName.trim();
    return '${f.isEmpty ? '' : f[0]}${l.isEmpty ? '' : l[0]}'.toUpperCase();
  }
}
