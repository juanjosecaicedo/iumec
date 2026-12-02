import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_schedule_editor_provider.dart';
import 'worship_confirm_dialog.dart';

/// Publishes the plan, which invites everyone on it, after asking.
class WorshipPublishBar extends StatelessWidget {
  final WorshipScheduleEditorProvider editor;
  const WorshipPublishBar({super.key, required this.editor});

  Future<void> _publish(BuildContext context) async {
    final ok = await showWorshipConfirm(
      context,
      title: 'Publicar programación',
      message: 'Se invitará a todas las personas programadas. ¿Publicar ahora?',
      confirmLabel: 'Publicar ahora',
    );
    if (!ok || !context.mounted) return;
    final done = await editor.publish();
    if (!context.mounted) return;
    showWorshipMessage(
      context,
      done ? 'Programación publicada' : editor.actionError,
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = editor.plan!;
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: cs.outlineVariant)),
        ),
        child: plan.isDraft
            ? SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: editor.busy ? null : () => _publish(context),
                  child: Text(context.tr('Publicar y avisar a todos')),
                ),
              )
            : Text(
                context.tr(
                  'Publicada. Quien programes ahora recibe su invitación al instante.',
                ),
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
      ),
    );
  }
}
