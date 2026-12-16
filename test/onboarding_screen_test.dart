import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:iumec/core/l10n/app_localization_delegates.dart';
import 'package:iumec/presentation/screens/onboarding_screen.dart';

Widget _app({
  Size size = const Size(390, 844),
  bool identified = false,
  ValueChanged<OnboardingExit>? onFinish,
}) =>
    MaterialApp(
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: appLocalizationDelegates,
      home: OnboardingScreen(onFinish: onFinish ?? (_) {}, identified: identified),
    );

/// The illustrations loop forever; with reduced motion they hold still, so
/// pumpAndSettle can finish.
void _stillMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('walks the steps with Comenzar / Siguiente and Atrás', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    _stillMotion(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.text('Bienvenido a IUMEC'), findsOneWidget);

    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    expect(find.text('Aprende jugando'), findsOneWidget);

    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenido a IUMEC'), findsOneWidget);
  });

  testWidgets('Omitir jumps to the last step with the three ways to start', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    _stillMotion(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Omitir'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo quieres empezar?'), findsOneWidget);
    expect(find.text('Identificarme con mi cédula'), findsOneWidget);
    expect(find.text('Soy nuevo, quiero registrarme'), findsOneWidget);
    expect(find.text('Explorar primero'), findsOneWidget);
    expect(find.text('Omitir'), findsNothing);
  });

  testWidgets('wide windows show the list of steps beside the text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 820));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    _stillMotion(tester);
    await tester.pumpWidget(_app(size: const Size(1280, 820)));
    await tester.pumpAndSettle();
    expect(find.text('Notificaciones y ubicación'), findsOneWidget);

    await tester.tap(find.text('Citas y comunidad'));
    await tester.pumpAndSettle();
    expect(find.text('Cerca de tu comunidad'), findsOneWidget);
  });

  testWidgets('a member with a session only gets "Ir al inicio" at the end', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    _stillMotion(tester);
    await tester.pumpWidget(_app(identified: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Omitir'));
    await tester.pumpAndSettle();
    expect(find.text('Ir al inicio'), findsOneWidget);
    expect(find.text('Identificarme con mi cédula'), findsNothing);
    expect(find.text('Soy nuevo, quiero registrarme'), findsNothing);
  });
}
