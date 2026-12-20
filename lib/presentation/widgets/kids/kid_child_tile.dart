import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/kids/kid_child.dart';
import '../../providers/kids_checkin_provider.dart';
import 'kid_age_text.dart';
import 'kid_care_sheet.dart';

class KidChildTile extends StatelessWidget {
  final KidChild child;
  final int memberId;
  const KidChildTile({super.key, required this.child, required this.memberId});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final details = [
      kidAgeText(context, child.ageMonths),
      if (child.suggestedRoom != null) child.suggestedRoom!,
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        minVerticalPadding: 12,
        leading: CircleAvatar(
          backgroundColor: scheme.surfaceContainer,
          child: Text(child.firstName.isEmpty ? '?' : child.firstName[0], style: TextStyle(color: scheme.onSurface)),
        ),
        title: Text(child.fullName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(details),
            if (child.hasAllergies)
              Text(context.tr('Alergia: {allergies}').replaceAll('{allergies}', child.allergies!),
                  style: TextStyle(color: scheme.error)),
          ],
        ),
        trailing: const Icon(Icons.edit_note_outlined),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => ChangeNotifierProvider.value(
            value: context.read<KidsCheckinProvider>(),
            child: KidCareSheet(child: child, memberId: memberId),
          ),
        ),
      ),
    );
  }
}
