import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_birthday.dart';
import '../../../design_system.dart';

class BirthdaysListCard extends StatelessWidget {
  final List<MemberBirthday> birthdays;
  const BirthdaysListCard({super.key, required this.birthdays});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cake_outlined, color: LuminaFaithDesignSystem.textPrimary),
                const SizedBox(width: 8),
                Text(
                  context.tr('Próximos Cumpleaños'),
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (birthdays.isEmpty)
              Text(
                context.tr('No hay cumpleaños en los próximos 10 días.'),
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
              )
            else
              for (final b in birthdays)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: LuminaFaithDesignSystem.surfaceMuted,
                    child: Text(
                      b.firstName.isNotEmpty ? b.firstName[0] : '?',
                      style: const TextStyle(
                        color: LuminaFaithDesignSystem.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    b.fullName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  trailing: Text(
                    b.birthDate,
                    style: TextStyle(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
