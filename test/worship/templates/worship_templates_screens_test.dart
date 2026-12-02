import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/domain/entities/worship_ability.dart';
import 'package:iumec/domain/repositories/worship_access_repository.dart';
import 'package:iumec/domain/usecases/get_worship_access_usecase.dart';
import 'package:iumec/presentation/providers/worship_access_provider.dart';
import 'package:iumec/presentation/providers/worship_reminder_rules_provider.dart';
import 'package:iumec/presentation/providers/worship_template_form_provider.dart';
import 'package:iumec/presentation/providers/worship_templates_provider.dart';
import 'package:iumec/presentation/screens/worship/worship_reminder_rules_screen.dart';
import 'package:iumec/presentation/screens/worship/worship_template_form_screen.dart';
import 'package:iumec/presentation/screens/worship/worship_templates_screen.dart';
import 'package:iumec/presentation/widgets/worship/organize/worship_reminders_row.dart';
import 'package:iumec/presentation/widgets/worship/organize/worship_templates_row.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'fake_worship_templates_repository.dart';

class _Access implements WorshipAccessRepository {
  final Set<WorshipAbility> abilities;
  _Access(this.abilities);
  @override
  Future<WorshipAccessInfo> getAccess() async =>
      WorshipAccessInfo(hasAccess: true, abilities: abilities);
}

Future<WorshipAccessProvider> _access(Set<WorshipAbility> abilities) async {
  final p = WorshipAccessProvider(GetWorshipAccessUseCase(_Access(abilities)));
  await p.load();
  return p;
}

Widget _app(List<SingleChildWidget> providers, Widget home) => MultiProvider(
  providers: providers,
  child: MaterialApp(home: home),
);

void main() {
  late FakeWorshipTemplatesRepository repo;
  setUp(() => repo = FakeWorshipTemplatesRepository());

  testWidgets('templates row shows names, empty text and fails quietly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorshipTemplatesRow(provider: templatesProvider(repo)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Templates'), findsOneWidget);
    expect(find.text('Culto dominical, Vigilia'), findsOneWidget);

    repo.templates = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          key: const ValueKey('empty'),
          body: WorshipTemplatesRow(provider: templatesProvider(repo)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No templates'), findsOneWidget);

    repo.failure = const NetworkFailure();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          key: const ValueKey('err'),
          body: WorshipTemplatesRow(provider: templatesProvider(repo)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Templates'), findsOneWidget);
    expect(find.text('No templates'), findsNothing);
  });

  testWidgets('reminders row shows count, empty text and fails quietly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorshipRemindersRow(provider: rulesProvider(repo)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('1 active rule'), findsOneWidget);

    repo.rules = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          key: const ValueKey('empty'),
          body: WorshipRemindersRow(provider: rulesProvider(repo)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No rules'), findsOneWidget);

    repo.failure = const NetworkFailure();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          key: const ValueKey('err'),
          body: WorshipRemindersRow(provider: rulesProvider(repo)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('No rules'), findsNothing);
  });

  testWidgets('templates screen uses a template and reports the result', (
    tester,
  ) async {
    final access = await _access({WorshipAbility.schedule});
    await tester.pumpWidget(
      _app([
        ChangeNotifierProvider<WorshipAccessProvider>.value(value: access),
        ChangeNotifierProvider<WorshipTemplatesProvider>.value(
          value: templatesProvider(repo),
        ),
      ], const WorshipTemplatesScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Culto dominical'), findsOneWidget);
    expect(find.text('2 moments · 1 position'), findsOneWidget);
    expect(find.byTooltip('New template'), findsNothing);
    expect(find.byTooltip('Delete Culto dominical'), findsNothing);

    await tester.tap(find.text('Use').first);
    await tester.pumpAndSettle();
    expect(find.text('Culto de domingo'), findsOneWidget);
    await tester.tap(find.text('Culto de domingo'));
    await tester.pumpAndSettle();
    expect(repo.usedTemplate, 1);
    expect(find.text('Schedule created'), findsOneWidget);
    expect(find.textContaining('2 people scheduled'), findsOneWidget);
    expect(find.textContaining('Ana'), findsOneWidget);
    expect(find.textContaining('Batería'), findsOneWidget);
  });

  testWidgets('templates screen deletes with confirmation for managers', (
    tester,
  ) async {
    final access = await _access({WorshipAbility.manageSettings});
    await tester.pumpWidget(
      _app([
        ChangeNotifierProvider<WorshipAccessProvider>.value(value: access),
        ChangeNotifierProvider<WorshipTemplatesProvider>.value(
          value: templatesProvider(repo),
        ),
      ], const WorshipTemplatesScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('New template'), findsOneWidget);
    expect(find.text('Use'), findsNothing);

    await tester.tap(find.byTooltip('Delete Culto dominical'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Culto dominical'), findsNothing);
    expect(find.text('Vigilia'), findsOneWidget);
  });

  testWidgets('template form creates a template with a moment and saves', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app([
        ChangeNotifierProvider<WorshipTemplateFormProvider>.value(
          value: formProvider(repo),
        ),
      ], const WorshipTemplateFormScreen()),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Vigilia especial');
    await tester.tap(find.text('Add moment'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextField),
          )
          .first,
      'Bienvenida',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Save'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bienvenida'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.saved!.name, 'Vigilia especial');
    expect(repo.saved!.moments.single.title, 'Bienvenida');
  });

  testWidgets('reminder rules screen lists, adds (and shows 422) and deletes', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app([
        ChangeNotifierProvider<WorshipReminderRulesProvider>.value(
          value: rulesProvider(repo),
        ),
      ], const WorshipReminderRulesScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('3 days before'), findsOneWidget);

    repo.saveFailure = const ValidationFailure(
      'x',
      fieldErrors: {
        'days_before': ['Ya existe una regla igual.'],
      },
    );
    await tester.tap(find.text('New rule'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Ya existe una regla igual.'), findsOneWidget);

    repo.saveFailure = null;
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.savedRule, isNotNull);

    await tester.tap(find.byTooltip('Delete rule').first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.rules, isEmpty);
    expect(find.textContaining('1 day before'), findsOneWidget);
  });
}
