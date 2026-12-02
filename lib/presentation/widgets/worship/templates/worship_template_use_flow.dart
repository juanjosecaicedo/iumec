import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../domain/entities/worship_template.dart';
import '../../../providers/worship_templates_provider.dart';
import '../organize/worship_confirm_dialog.dart';
import '../organize/worship_source_sheet.dart';
import 'worship_template_result_sheet.dart';

/// Picks what to plan, creates the plan from [template] and reports the result.
Future<void> useWorshipTemplate(
  BuildContext context,
  WorshipTemplate template,
) async {
  final p = context.read<WorshipTemplatesProvider>();
  final sources = await p.pendingSources();
  if (!context.mounted) return;
  if (sources == null) return showWorshipMessage(context, p.actionError);
  final source = await showWorshipSourceSheet(context, sources);
  if (source == null || !context.mounted) return;
  final result = await p.createPlan(template, source);
  if (!context.mounted) return;
  if (result == null) return showWorshipMessage(context, p.actionError);
  await showWorshipTemplateResult(context, result);
}

/// Asks, then deletes [template]; the plans made from it are kept.
Future<void> deleteWorshipTemplate(
  BuildContext context,
  WorshipTemplate template,
) async {
  final p = context.read<WorshipTemplatesProvider>();
  final ok = await showWorshipConfirm(
    context,
    title: 'Eliminar plantilla',
    message: 'Las programaciones creadas con ella se conservan.',
    confirmLabel: 'Eliminar',
    destructive: true,
  );
  if (!ok) return;
  await p.remove(template);
  if (context.mounted) showWorshipMessage(context, p.actionError);
}
