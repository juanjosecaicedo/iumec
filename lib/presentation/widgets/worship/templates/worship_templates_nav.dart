import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../domain/entities/worship_template.dart';
import '../../../providers/worship_access_provider.dart';
import '../../../providers/worship_reminder_rules_provider.dart';
import '../../../providers/worship_template_form_provider.dart';
import '../../../providers/worship_templates_provider.dart';
import '../../../screens/worship/worship_reminder_rules_screen.dart';
import '../../../screens/worship/worship_template_form_screen.dart';
import '../../../screens/worship/worship_templates_screen.dart';

Future<T?> _push<T>(BuildContext context, Widget Function() page) {
  final access = context.read<WorshipAccessProvider>();
  return Navigator.of(context).push<T>(
    MaterialPageRoute(
      builder: (_) =>
          ChangeNotifierProvider.value(value: access, child: page()),
    ),
  );
}

Future<void> openWorshipTemplates(
  BuildContext context,
  WorshipTemplatesProvider provider,
) => _push<void>(
  context,
  () => ChangeNotifierProvider.value(
    value: provider,
    child: const WorshipTemplatesScreen(),
  ),
);

/// Opens the form; true when a template was saved.
Future<bool?> openWorshipTemplateForm(
  BuildContext context, [
  WorshipTemplate? template,
]) => _push<bool>(
  context,
  () => ChangeNotifierProvider(
    create: (_) => sl<WorshipTemplateFormProvider>(),
    child: WorshipTemplateFormScreen(template: template),
  ),
);

Future<void> openWorshipReminderRules(
  BuildContext context,
  WorshipReminderRulesProvider provider,
) => _push<void>(
  context,
  () => ChangeNotifierProvider.value(
    value: provider,
    child: const WorshipReminderRulesScreen(),
  ),
);
