import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Navigation and Home Redesign Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const IumecApp());

    // Verify initial home screen content is present
    expect(find.text('Bienvenidos a Casa'), findsOneWidget);
    expect(find.text('IUMEC'), findsOneWidget);
    expect(find.text('Acciones Rápidas'), findsOneWidget);

    // Find the bottom navigation tabs
    final inicioTab = find.text('Inicio');
    final iglesiasTab = find.text('Iglesias');
    final registroTab = find.text('Registro');

    expect(inicioTab, findsOneWidget);
    expect(iglesiasTab, findsOneWidget);
    expect(registroTab, findsOneWidget);

    // Tap "Iglesias" tab
    await tester.tap(iglesiasTab);
    await tester.pumpAndSettle();

    // Verify Iglesias page loaded
    expect(find.text('Nuestras Iglesias'), findsOneWidget);
    expect(find.text('Sede Central IUMEC'), findsOneWidget);

    // Tap "Registro" tab
    await tester.tap(registroTab);
    await tester.pumpAndSettle();

    // Verify Registro page loaded
    expect(find.text('Únete a la Comunidad'), findsOneWidget);

    // Fill in the registration form
    final nameField = find.widgetWithText(TextFormField, 'Nombre completo');
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Juan Perez');

    final emailField = find.widgetWithText(TextFormField, 'Correo electrónico');
    await tester.ensureVisible(emailField);
    await tester.enterText(emailField, 'juan.perez@example.com');

    final phoneField = find.widgetWithText(TextFormField, 'Número de teléfono');
    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, '1234567890');

    // Select church from dropdown
    final dropdownField = find.widgetWithText(
      DropdownButtonFormField<String>,
      'Tu iglesia local más cercana',
    );
    await tester.ensureVisible(dropdownField);
    await tester.tap(dropdownField);
    await tester.pumpAndSettle();

    // Tap the first church option (dropdown item)
    // Note: in Flutter tests, dropdown items display in popups. The dropdown item itself displays as a widget with text.
    final dropdownItem = find.text('Sede Central IUMEC').last;
    await tester.tap(dropdownItem);
    await tester.pumpAndSettle();

    // Scroll to and click the Submit Button
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Enviar Registro'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Enviar Registro'));
    await tester.pumpAndSettle();

    // Verify success state
    expect(find.text('¡Registro Exitoso!'), findsOneWidget);
    expect(find.textContaining('Juan Perez'), findsOneWidget);
  });
}
