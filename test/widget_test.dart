import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/main.dart';
import 'package:iumec/presentation/widgets/bottom_nav_bar.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    setupDependencies();
  });

  testWidgets('Navigation and Home Redesign Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const IumecApp());

    // Verify initial home screen content is present (without quick actions grid)
    expect(find.text('Bienvenidos a Casa'), findsOneWidget);
    expect(find.text('IUMEC'), findsOneWidget);
    expect(find.text('Acciones Rápidas'), findsNothing);
    expect(find.byIcon(Icons.menu), findsOneWidget);

    // Find the bottom navigation tabs
    final navBarFinder = find.byType(BottomNavBar);
    final inicioTab = find.descendant(of: navBarFinder, matching: find.bySemanticsLabel('Inicio'));
    final sedesTab = find.descendant(of: navBarFinder, matching: find.bySemanticsLabel('Sedes'));
    final registroTab = find.descendant(of: navBarFinder, matching: find.bySemanticsLabel('Registro'));

    expect(inicioTab, findsOneWidget);
    expect(sedesTab, findsOneWidget);
    expect(registroTab, findsOneWidget);

    // Tap "Sedes" tab
    await tester.tap(sedesTab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Sedes page loaded
    expect(find.text('Nuestras Sedes'), findsOneWidget);

    // Tap "Registro" tab
    await tester.tap(registroTab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Registro page loaded
    expect(find.text('Únete a la Comunidad'), findsOneWidget);

    // Fill in the registration form
    final nameField = find.widgetWithText(TextFormField, 'Nombres *');
    if (nameField.evaluate().isNotEmpty) {
      await tester.ensureVisible(nameField);
      await tester.enterText(nameField, 'Juan Perez');

      final emailField = find.widgetWithText(TextFormField, 'Correo electrónico *');
      if (emailField.evaluate().isNotEmpty) {
        await tester.ensureVisible(emailField);
        await tester.enterText(emailField, 'juan.perez@example.com');
      }

      final phoneField = find.widgetWithText(TextFormField, 'Teléfono / Celular *');
      if (phoneField.evaluate().isNotEmpty) {
        await tester.ensureVisible(phoneField);
        await tester.enterText(phoneField, '1234567890');
      }
    }

    final dropdownField = find.widgetWithText(
      DropdownButtonFormField<String>,
      'Tu iglesia local más cercana',
    );
    if (dropdownField.evaluate().isNotEmpty) {
      await tester.ensureVisible(dropdownField);
      await tester.tap(dropdownField);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    final submitBtn = find.widgetWithText(ElevatedButton, 'Guardar Miembro');
    if (submitBtn.evaluate().isNotEmpty) {
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
  });
}
