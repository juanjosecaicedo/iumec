import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/main.dart';
import 'package:iumec/presentation/widgets/adaptive_navigation_rail.dart';
import 'package:iumec/presentation/widgets/bottom_nav_bar.dart';
import 'package:iumec/presentation/widgets/sidebar/app_docked_sidebar.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    setupDependencies();
  });

  testWidgets('Navigation and Home Redesign Test (compact mobile < 600px)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const IumecApp());

    expect(find.text('Bienvenidos a Casa'), findsOneWidget);
    expect(find.text('IUMEC'), findsOneWidget);
    expect(find.text('Acciones Rápidas'), findsNothing);
    expect(find.byIcon(Icons.menu), findsOneWidget);

    final navBarFinder = find.byType(BottomNavBar);
    final inicioTab = find.descendant(
      of: navBarFinder,
      matching: find.bySemanticsLabel('Inicio'),
    );
    final sedesTab = find.descendant(
      of: navBarFinder,
      matching: find.bySemanticsLabel('Sedes'),
    );
    final registroTab = find.descendant(
      of: navBarFinder,
      matching: find.bySemanticsLabel('Registro'),
    );

    expect(inicioTab, findsOneWidget);
    expect(sedesTab, findsOneWidget);
    expect(registroTab, findsOneWidget);

    await tester.tap(sedesTab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Nuestras Sedes'), findsOneWidget);

    await tester.tap(registroTab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text('Te damos la bienvenida a la familia IUMEC'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 16));
  });

  testWidgets('Adaptive Navigation shows NavigationRail on tablet (600-839px)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const IumecApp());

    expect(find.byType(AdaptiveNavigationRail), findsOneWidget);
    expect(find.byType(BottomNavBar), findsNothing);
    expect(find.byType(AppDockedSidebar), findsNothing);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    await tester.pump(const Duration(seconds: 16));
  });

  testWidgets(
    'Adaptive Navigation shows AppDockedSidebar on expanded desktop (>= 840px)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const IumecApp());

      expect(find.byType(AppDockedSidebar), findsOneWidget);
      expect(find.byType(AdaptiveNavigationRail), findsNothing);
      expect(find.byType(BottomNavBar), findsNothing);
      expect(find.byIcon(Icons.menu), findsNothing);

      await tester.tap(find.text('Eventos'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Eventos e Inscripciones'), findsOneWidget);
      expect(find.byType(AppDockedSidebar), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Configuración'),
        200,
        scrollable: find.descendant(
          of: find.byType(AppDockedSidebar),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text('Configuración'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AppDockedSidebar), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsNothing);
      await tester.pump(const Duration(seconds: 16));
    },
  );
}
