import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/worship_date_format.dart';
import '../../../providers/worship_schedule_editor_provider.dart';
import 'worship_confirm_dialog.dart';
import 'worship_person_launcher.dart';
import 'worship_slot_row.dart';

extension on String {
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

/// Plan header and one row per position (several when many people serve in it).
class WorshipScheduleSlots extends StatelessWidget {
  final WorshipScheduleEditorProvider editor;
  const WorshipScheduleSlots({super.key, required this.editor});

  @override
  Widget build(BuildContext context) {
    final plan = editor.plan!;
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          plan.title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          worshipDayAndTime(locale, plan.startsAt).capitalized,
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        if (editor.positions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              context.tr('Aún no hay posiciones. Créalas en Organizar.'),
              textAlign: TextAlign.center,
            ),
          ),
        for (final pos in editor.positions) ...[
          if (plan.peopleIn(pos.id).isEmpty)
            WorshipSlotRow(
              position: pos,
              onAdd: () => showWorshipPersonSheet(context, editor, pos),
            ),
          for (final (i, person) in plan.peopleIn(pos.id).indexed)
            WorshipSlotRow(
              position: pos,
              person: person,
              showAdd: i == plan.peopleIn(pos.id).length - 1,
              onAdd: () => showWorshipPersonSheet(context, editor, pos),
              onRemove: () async {
                final ok = await editor.remove(person);
                if (context.mounted && !ok) {
                  showWorshipMessage(context, editor.actionError);
                }
              },
            ),
        ],
      ],
    );
  }
}
