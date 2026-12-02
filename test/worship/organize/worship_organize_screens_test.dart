import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/worship_ability.dart';
import 'package:iumec/presentation/providers/worship_access_provider.dart';
import 'package:iumec/presentation/providers/worship_organizers_provider.dart';
import 'package:iumec/presentation/providers/worship_organize_provider.dart';
import 'package:iumec/presentation/providers/worship_schedule_editor_provider.dart';
import 'package:iumec/presentation/providers/worship_scheduling_provider.dart';
import 'package:iumec/presentation/providers/worship_settings_provider.dart';
import 'package:iumec/presentation/screens/worship/worship_organize_groups_screen.dart';
import 'package:iumec/presentation/screens/worship/worship_organize_organizers_screen.dart';
import 'package:iumec/presentation/screens/worship/worship_organize_positions_screen.dart';
import 'package:iumec/presentation/screens/worship/worship_organize_schedule_screen.dart';
import 'package:iumec/presentation/screens/worship/worship_organize_scheduling_screen.dart';
import 'package:iumec/presentation/widgets/worship/organize/worship_organize_view.dart';
import 'package:iumec/presentation/widgets/worship/organize/worship_reminders_row.dart';
import 'package:iumec/presentation/widgets/worship/organize/worship_templates_row.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'builders.dart';
import 'fake_worship_organize_repository.dart';

Widget app(List<SingleChildWidget> providers, Widget home) => MultiProvider(
  providers: providers,
  child: MaterialApp(home: home),
);

void main() {
  late FakeWorshipOrganizeRepository repo;
  setUp(() => repo = FakeWorshipOrganizeRepository());

  testWidgets('panel shows only the rows the abilities allow', (tester) async {
    final access = await accessWith({WorshipAbility.schedule});
    await tester.pumpWidget(
      app([
        ChangeNotifierProvider<WorshipAccessProvider>.value(value: access),
        ChangeNotifierProvider<WorshipOrganizeProvider>.value(
          value: panelProvider(repo),
        ),
      ], const WorshipOrganizeView()),
    );
    await tester.pumpAndSettle();
    expect(find.text('To schedule'), findsOneWidget);
    expect(find.text('Services and events'), findsOneWidget);
    expect(find.text('Schedule people'), findsOneWidget);
    expect(find.text('Worship groups'), findsNothing);
    expect(find.text('Organizers'), findsNothing);
    expect(find.byType(WorshipTemplatesRow), findsOneWidget);
    expect(find.byType(WorshipRemindersRow), findsNothing);
    expect(
      find.textContaining('services not scheduled or with empty spots'),
      findsOneWidget,
    );
    expect(find.text('PROGRAMACIÓN'), findsNothing);
    expect(find.text('SCHEDULE'), findsOneWidget);
  });

  testWidgets('admin panel shows ministry rows', (tester) async {
    final access = await accessWith(WorshipAbility.values.toSet());
    await tester.pumpWidget(
      app([
        ChangeNotifierProvider<WorshipAccessProvider>.value(value: access),
        ChangeNotifierProvider<WorshipOrganizeProvider>.value(
          value: panelProvider(repo),
        ),
      ], const WorshipOrganizeView()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Worship groups'), findsOneWidget);
    expect(find.text('Positions'), findsOneWidget);
    expect(find.text('Organizers'), findsOneWidget);
    expect(find.text('Alabanza Domingo'), findsOneWidget);
    expect(find.byType(WorshipTemplatesRow), findsOneWidget);
    expect(find.byType(WorshipRemindersRow), findsOneWidget);
  });

  testWidgets('scheduling list shows plans with their state', (tester) async {
    await tester.pumpWidget(
      app([
        ChangeNotifierProvider<WorshipSchedulingProvider>.value(
          value: schedulingProvider(repo),
        ),
      ], const WorshipOrganizeSchedulingScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Culto dominical'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('New schedule'), findsOneWidget);
  });

  testWidgets('editor warns about a conflict and schedules anyway', (
    tester,
  ) async {
    final editor = editorProvider(repo)..load(1);
    await tester.pumpWidget(
      app([
        ChangeNotifierProvider<WorshipScheduleEditorProvider>.value(
          value: editor,
        ),
      ], const WorshipOrganizeScheduleScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Voz principal'), findsOneWidget);
    expect(find.text('Unassigned'), findsNWidgets(3));
    expect(find.text('Culto dominical'), findsOneWidget);
    expect(find.textContaining('Sun 13 Dec · 10:00'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);

    await tester.tap(find.text('Coros'));
    await tester.pumpAndSettle();
    expect(find.text('Choose for Coros'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('Unavailable'), findsOneWidget);
    expect(find.text('Busy 10:00'), findsOneWidget);
    // Available first: Beto is listed above Lucía although she comes first.
    expect(
      tester.getTopLeft(find.text('Beto Rojas')).dy,
      lessThan(tester.getTopLeft(find.text('Lucía Pardo')).dy),
    );

    await tester.tap(find.text('Lucía Pardo'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);
    expect(
      find.textContaining('Lucía marked this date as unavailable'),
      findsOneWidget,
    );
    expect(find.textContaining('Reason: viaje.'), findsOneWidget);

    await tester.tap(find.text('Choose someone else'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule anyway'), findsNothing);

    await tester.tap(find.text('Óscar Vega'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Óscar is already scheduled in «Ensayo general»'),
      findsOneWidget,
    );

    await tester.tap(find.text('Lucía Pardo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schedule anyway'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['assign:10:true']);
    expect(find.text('Lucía Pardo · Leads', skipOffstage: false), findsNothing);
    expect(find.text('Lucía Pardo'), findsOneWidget);

    await tester.tap(find.text('Publish and notify everyone'));
    await tester.pumpAndSettle();
    expect(find.text('Publish schedule'), findsOneWidget);
  });

  testWidgets('organizers screen lists roles and people', (tester) async {
    await tester.pumpWidget(
      app([
        ChangeNotifierProvider<WorshipOrganizersProvider>.value(
          value: organizersProvider(repo),
        ),
        ChangeNotifierProvider<WorshipSettingsProvider>.value(
          value: settingsProvider(repo),
        ),
      ], const WorshipOrganizeOrganizersScreen(currentMemberId: 10)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Administrative direction'), findsOneWidget);
    expect(find.textContaining('Diana Peña'), findsOneWidget);
    expect(find.textContaining('· you'), findsOneWidget);
    expect(find.byTooltip('Remove Diana Peña'), findsNothing);
    expect(find.text('Add organizer'), findsOneWidget);
    expect(find.text('Assign someone'), findsWidgets);
  });

  testWidgets('groups and positions screens list their items', (tester) async {
    final settings = settingsProvider(repo);
    await tester.pumpWidget(
      app([
        ChangeNotifierProvider<WorshipSettingsProvider>.value(value: settings),
      ], const WorshipOrganizeGroupsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Alabanza Domingo'), findsOneWidget);

    await tester.pumpWidget(
      app([
        ChangeNotifierProvider<WorshipSettingsProvider>.value(value: settings),
      ], const WorshipOrganizePositionsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Voz principal'), findsOneWidget);
    expect(find.text('Leads the worship'), findsOneWidget);
    expect(find.text('VOZ'), findsOneWidget);
    expect(find.text('OTHERS'), findsOneWidget);
  });

  testWidgets('position form takes a section and suggests the used ones', (
    tester,
  ) async {
    final settings = settingsProvider(repo);
    await tester.pumpWidget(
      app([
        ChangeNotifierProvider<WorshipSettingsProvider>.value(value: settings),
      ], const WorshipOrganizePositionsScreen()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New position').last);
    await tester.pumpAndSettle();
    expect(find.text('Section (optional)'), findsOneWidget);
    await tester.tap(find.widgetWithText(ActionChip, 'Voz'));
    await tester.enterText(find.byType(TextField).first, 'Bajo');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['save:Bajo:false:Voz']);
  });
}
