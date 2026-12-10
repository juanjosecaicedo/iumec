import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/design_system.dart';
import 'package:iumec/presentation/providers/auth_provider.dart';
import 'package:iumec/presentation/providers/churches_provider.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/providers/volunteering_config_provider.dart';
import 'package:iumec/presentation/widgets/navigation_app_bar.dart';
import 'package:iumec/presentation/widgets/sidebar/app_sidebar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Widget _buildHarness({
  required bool isOpen,
  required VoidCallback onClose,
  VoidCallback? onOpen,
  ThemeData? theme,
  int currentTabIndex = 0,
  ValueChanged<int>? onNavigateToTab,
}) {
  final focusNode = FocusNode();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: sl<AuthProvider>()),
      ChangeNotifierProvider.value(value: sl<MemberSessionProvider>()),
      ChangeNotifierProvider.value(value: sl<ChurchesProvider>()),
      ChangeNotifierProvider.value(value: sl<VolunteeringConfigProvider>()),
    ],
    child: MaterialApp(
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: theme ?? LuminaFaithDesignSystem.themeData,
      home: Stack(
        children: [
          Scaffold(
            appBar: NavigationAppBar(
              menuFocusNode: focusNode,
              onOpenMenu: onOpen ?? () {},
            ),
            body: const SizedBox.expand(),
          ),
          AppSidebar(
            isOpen: isOpen,
            currentTabIndex: currentTabIndex,
            returnFocusNode: focusNode,
            onClose: onClose,
            onNavigateToTab: onNavigateToTab ?? (_) {},
          ),
        ],
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    setupDependencies();
  });

  testWidgets('Hamburger button replaces settings gear and triggers open',
      (tester) async {
    var opened = false;
    await tester.pumpWidget(_buildHarness(
      isOpen: false,
      onClose: () {},
      onOpen: () => opened = true,
    ));

    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsNothing);

    await tester.tap(find.byIcon(Icons.menu));
    expect(opened, isTrue);
  });

  testWidgets('Sidebar renders quick actions, settings, version, and closes on Escape',
      (tester) async {
    var closed = false;
    await tester.pumpWidget(_buildHarness(
      isOpen: true,
      currentTabIndex: 1,
      onClose: () => closed = true,
    ));
    await tester.pumpAndSettle();

    expect(find.text('ACCIONES RÁPIDAS'), findsNothing);
    expect(find.text('Sedes'), findsOneWidget);
    expect(find.text('Eventos'), findsOneWidget);
    expect(find.text('Citas'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Configuración'), 200);
    expect(find.text('Configuración'), findsOneWidget);
    expect(find.textContaining('1.22.0'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(closed, isTrue);
  });

  testWidgets('Sidebar supports dark theme without errors', (tester) async {
    await tester.pumpWidget(_buildHarness(
      isOpen: true,
      theme: LuminaFaithDesignSystem.darkThemeData,
      onClose: () {},
    ));
    await tester.pumpAndSettle();

    expect(find.text('ACCIONES RÁPIDAS'), findsNothing);
    expect(find.text('Sedes'), findsOneWidget);
  });

  testWidgets('Selecting Eventos or Configuración navigates via tab index instead of pushing a route',
      (tester) async {
    int? selectedIndex;
    var closed = false;
    await tester.pumpWidget(_buildHarness(
      isOpen: true,
      onClose: () => closed = true,
      onNavigateToTab: (idx) => selectedIndex = idx,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Eventos'));
    await tester.pump();
    expect(closed, isTrue);
    expect(selectedIndex, isNotNull);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
  });
}
