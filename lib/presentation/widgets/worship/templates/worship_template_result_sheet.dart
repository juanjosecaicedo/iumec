import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_template_plan_result.dart';
import '../../../screens/worship/worship_plan_detail_screen.dart';
import '../organize/worship_sheet_frame.dart';
import 'worship_template_issue_list.dart';

/// What the template did: people scheduled, skipped, warnings and open slots.
Future<void> showWorshipTemplateResult(
  BuildContext context,
  WorshipTemplatePlanResult result,
) async {
  final open = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _Result(result: result),
  );
  if (open != true || !context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => WorshipPlanDetailScreen(planId: result.planId),
    ),
  );
}

class _Result extends StatelessWidget {
  final WorshipTemplatePlanResult result;
  const _Result({required this.result});

  @override
  Widget build(BuildContext context) {
    final n = result.scheduledCount;
    return WorshipSheetFrame(
      title: 'Programación creada',
      subtitle: 'Quedó en borrador.',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$n ${context.tr(n == 1 ? 'persona programada' : 'personas programadas')}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            WorshipTemplateIssueList(
              title: 'No se pudo programar',
              issues: result.skipped,
              destructive: true,
            ),
            WorshipTemplateIssueList(
              title: 'Programadas con conflicto',
              issues: result.warnings,
            ),
            WorshipTemplateIssueList(
              title: 'Puestos sin persona',
              issues: result.openPositions,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.tr('Abrir programación')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
