import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/core/l10n/app_localization_delegates.dart';
import 'package:iumec/domain/entities/daily_verse_my_assignment.dart';
import 'package:iumec/presentation/providers/daily_verse_assignment_provider.dart';
import 'package:iumec/presentation/providers/daily_verse_submit_provider.dart';
import 'package:iumec/presentation/screens/daily_verse_submit/daily_verse_submit_screen.dart';
import 'package:iumec/presentation/widgets/my_daily_verses/assignment/assignment_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/fake_daily_verse_assignments.dart';

Widget _app(DailyVerseAssignmentProvider assignments, Widget child) => ChangeNotifierProvider.value(
      value: assignments,
      child: MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: appLocalizationDelegates,
        home: Scaffold(body: child),
      ),
    );

Future<DailyVerseAssignmentProvider> _provider(String? status) async {
  final repo = FakeAssignmentsRepository();
  if (status != null) repo.response = assignmentResponse(status);
  final provider = DailyVerseAssignmentProvider(repo);
  await provider.refresh(memberId: 1);
  return provider;
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('es_CO', null);
    await initializeDateFormatting('en', null);
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('A · an invitation asks to accept or decline', (tester) async {
    await tester.pumpWidget(_app(await _provider('notified'), const AssignmentCard()));
    await tester.pump();
    expect(find.textContaining('Fuiste elegido'), findsOneWidget);
    expect(find.text('Aceptar'), findsOneWidget);
    expect(find.text('No puedo'), findsOneWidget);
  });

  testWidgets('B · once accepted it offers to upload the verse', (tester) async {
    await tester.pumpWidget(_app(await _provider('accepted'), const AssignmentCard()));
    await tester.pump();
    expect(find.textContaining('Comparte el versículo del'), findsOneWidget);
    expect(find.text('Subir'), findsOneWidget);
    expect(tester.getSize(find.byType(AssignmentCard)).height, lessThan(120));
  });

  testWidgets('C · changes requested shows the reason', (tester) async {
    await tester.pumpWidget(_app(await _provider('changes_requested'), const AssignmentCard()));
    await tester.pump();
    expect(find.textContaining('ruido de fondo'), findsOneWidget);
    expect(find.text('Corregir y reenviar'), findsOneWidget);
  });

  testWidgets('E · an assignment that went away is told once', (tester) async {
    final provider = await _provider('accepted');
    await provider.markGone();
    await tester.pumpWidget(_app(provider, const AssignmentCard()));
    await tester.pump();
    expect(find.text('Esta asignación ya no está a tu nombre'), findsOneWidget);
    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.text('Esta asignación ya no está a tu nombre'), findsNothing);
  });

  for (final size in const [Size(390, 844), Size(1280, 820)]) {
    testWidgets('the form checks step 1 before moving on (${size.width.toInt()} px)', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = FakeAssignmentsRepository();
      final assignment = assignmentResponse('accepted').assignment!;
      final form = ChangeNotifierProvider(
        create: (_) => DailyVerseSubmitProvider(repo)..start(assignment, const DailyVerseConfig()),
        child: const DailyVerseSubmitScreen(),
      );
      await tester.pumpWidget(_app(await _provider('accepted'), form));
      await tester.pump();
      expect(find.text('Contenido del versículo'), findsOneWidget);
      expect(find.text('Vista previa en vivo'), size.width >= 840 ? findsOneWidget : findsNothing);

      await tester.tap(find.text('Siguiente: diseño'));
      await tester.pump();
      expect(find.text('Ingresa el texto del versículo.'), findsOneWidget);
      expect(find.text('Indica los versículos'), findsOneWidget);
    });
  }
}
