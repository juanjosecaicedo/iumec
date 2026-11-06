import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/domain/entities/church.dart';
import 'package:iumec/domain/entities/church_page.dart';
import 'package:iumec/domain/usecases/get_churches_paged_usecase.dart';
import 'package:iumec/presentation/providers/registration_provider.dart';
import 'package:iumec/presentation/screens/registration_screen.dart';
import 'package:provider/provider.dart';

class _FakeGetChurchesPagedUseCase implements GetChurchesPagedUseCase {
  @override
  Future<ChurchPage> call(GetChurchesPagedParams params) async {
    return const ChurchPage(
      items: [
        Church(
          id: '1',
          name: 'IUMEC Central',
          city: 'Medellín',
          state: 'Antioquia',
        ),
      ],
      currentPage: 1,
      lastPage: 1,
      total: 1,
    );
  }
}

void main() {
  late GetChurchesPagedUseCase originalGetChurches;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    setupDependencies();
    originalGetChurches = sl<GetChurchesPagedUseCase>();
    sl.allowReassignment = true;
    sl.registerLazySingleton<GetChurchesPagedUseCase>(
      () => _FakeGetChurchesPagedUseCase(),
    );
  });

  tearDownAll(() {
    sl.registerLazySingleton<GetChurchesPagedUseCase>(
      () => originalGetChurches,
    );
    sl.allowReassignment = false;
  });

  testWidgets(
    'Registration form validates all required fields and renders Step 3 cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (_) => sl<RegistrationProvider>(),
            child: const RegistrationScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final nextBtn = find.widgetWithText(ElevatedButton, 'Siguiente paso');

      // Step 1: Attempt to advance without filling anything
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pump();

      // Still on Step 1 and required errors are shown
      expect(find.text('Identificación Básica'), findsOneWidget);
      expect(find.text('Selecciona tu estado civil'), findsOneWidget);

      // Fill Step 1 required fields
      await tester.enterText(
        find.byKey(const ValueKey('field_first_name')),
        'Carlos',
      );
      await tester.enterText(
        find.byKey(const ValueKey('field_last_name')),
        'Gomez',
      );

      final docTypeField = find.byKey(const ValueKey('field_doc_type'));
      await tester.ensureVisible(docTypeField);
      await tester.tap(docTypeField);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cédula de ciudadanía').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('field_doc_number')),
        '1020304050',
      );

      final genderField = find.byKey(const ValueKey('field_gender'));
      await tester.ensureVisible(genderField);
      await tester.tap(genderField);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Masculino').last);
      await tester.pumpAndSettle();

      final maritalField = find.byKey(const ValueKey('field_marital_status'));
      await tester.ensureVisible(maritalField);
      await tester.tap(maritalField);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Soltero/a').last);
      await tester.pumpAndSettle();

      // Birth date is still empty -> should not advance to Step 2 yet
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pump();
      expect(find.text('Identificación Básica'), findsOneWidget);
      expect(find.text('Requerido'), findsOneWidget);

      // Pick birth date
      final birthDateField = find.byKey(const ValueKey('field_birth_date'));
      await tester.ensureVisible(birthDateField);
      await tester.tap(birthDateField);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Requerido'), findsNothing);

      // Advance to Step 2
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify we are on Step 2
      expect(find.text('Información de Contacto'), findsOneWidget);

      // Attempt to advance without filling email, phone, or church
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pump();

      expect(find.text('El correo es requerido'), findsOneWidget);
      expect(find.text('El teléfono es requerido'), findsOneWidget);
      expect(find.text('Selecciona tu iglesia'), findsOneWidget);

      // Fill email and phone
      final emailField = find.byKey(const ValueKey('field_email'));
      await tester.ensureVisible(emailField);
      await tester.enterText(emailField, 'carlos@example.com');
      await tester.pump();
      expect(find.text('El correo es requerido'), findsNothing);

      final phoneField = find.byKey(const ValueKey('field_phone'));
      await tester.ensureVisible(phoneField);
      await tester.enterText(phoneField, '3001234567');
      await tester.pump();
      expect(find.text('El teléfono es requerido'), findsNothing);

      // Select church
      final churchSelector = find.byKey(const ValueKey('field_church'));
      await tester.ensureVisible(churchSelector);
      await tester.tap(churchSelector);
      await tester.pumpAndSettle();

      await tester.tap(find.text('IUMEC Central'));
      await tester.pumpAndSettle();
      expect(find.text('Selecciona tu iglesia'), findsNothing);

      // Advance to Step 3
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify Step 3 renders without ListTile assertion and without leaked email error
      expect(find.text('Trayectoria de Fe'), findsOneWidget);
      expect(
        find.text('Fecha de ingreso a la congregación'),
        findsOneWidget,
      );
      expect(find.text('El correo es requerido'), findsNothing);

      // Toggle both CheckboxListTiles to verify ink splash & Material ancestor work cleanly
      await tester.tap(
        find.text('He tomado profesión de fe / decisión por Cristo'),
      );
      await tester.pump();
      expect(find.text('Fecha de la decisión'), findsOneWidget);

      await tester.tap(find.text('He sido bautizado/a en agua'));
      await tester.pump();
      expect(find.text('Fecha de bautismo'), findsOneWidget);
    },
  );
}
