import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/data/sources/remote/member_remote_data_source.dart';
import 'package:iumec/domain/entities/church.dart';
import 'package:iumec/domain/entities/church_page.dart';
import 'package:iumec/domain/entities/register_member_params.dart';
import 'package:iumec/domain/repositories/member_repository.dart';
import 'package:iumec/domain/usecases/get_churches_paged_usecase.dart';
import 'package:iumec/domain/usecases/register_member_usecase.dart';
import 'package:iumec/presentation/providers/registration_provider.dart';
import 'package:iumec/presentation/screens/registration_screen.dart';
import 'package:provider/provider.dart';

class _FakeMemberRepository implements MemberRepository {
  RegisterMemberParams? lastParams;

  @override
  Future<void> registerMember(RegisterMemberParams params) async {
    lastParams = params;
  }
}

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
      expect(find.text('Fecha de ingreso a la congregación'), findsOneWidget);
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

      // Verify status selector defaults to Activo and allows selecting another status
      expect(find.text('Estado del miembro *'), findsOneWidget);
      expect(find.text('Activo'), findsOneWidget);

      await tester.ensureVisible(find.text('Activo'));
      await tester.tap(find.text('Activo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Trasladado').last);
      await tester.pumpAndSettle();
      expect(find.text('Trasladado'), findsOneWidget);
    },
  );

  testWidgets('Status selector sends selected status on registration submit', (
    WidgetTester tester,
  ) async {
    final fakeRepo = _FakeMemberRepository();
    final testProvider = RegistrationProvider(RegisterMemberUseCase(fakeRepo));

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<RegistrationProvider>.value(
          value: testProvider,
          child: const RegistrationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Step 1
    await tester.enterText(
      find.byKey(const ValueKey('field_first_name')),
      'Ana',
    );
    await tester.enterText(
      find.byKey(const ValueKey('field_last_name')),
      'Ruiz',
    );
    await tester.tap(find.byKey(const ValueKey('field_doc_type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cédula de ciudadanía').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('field_doc_number')),
      '987654',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('field_birth_date')));
    await tester.tap(find.byKey(const ValueKey('field_birth_date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('field_gender')));
    await tester.tap(find.byKey(const ValueKey('field_gender')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Femenino').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('field_marital_status')),
    );
    await tester.tap(find.byKey(const ValueKey('field_marital_status')));
    await tester.pumpAndSettle();
    expect(find.text('Unión libre'), findsWidgets);
    await tester.tap(find.text('Unión libre').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Siguiente paso'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Siguiente paso'));
    await tester.pumpAndSettle();

    // Step 2
    await tester.enterText(
      find.byKey(const ValueKey('field_email')),
      'ana@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('field_phone')),
      '3001112233',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('field_church')));
    await tester.tap(find.byKey(const ValueKey('field_church')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('IUMEC Central'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Siguiente paso'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Siguiente paso'));
    await tester.pumpAndSettle();

    // Step 3: Change status to Inactivo, add skills via Enter & delete one, and submit
    await tester.ensureVisible(find.text('Activo'));
    await tester.tap(find.text('Activo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inactivo').last);
    await tester.pumpAndSettle();

    final skillsField = find.byKey(const ValueKey('field_skills_input'));
    await tester.ensureVisible(skillsField);
    await tester.enterText(skillsField, 'Guitarra');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Guitarra'), findsOneWidget);

    // Duplicate (case-insensitive) should not duplicate chip
    await tester.enterText(skillsField, 'guitarra');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(Chip), findsOneWidget);

    await tester.enterText(skillsField, 'Canto');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.enterText(skillsField, 'Audio');
    await tester.tap(find.byKey(const ValueKey('btn_add_skill')));
    await tester.pumpAndSettle();
    expect(find.byType(Chip), findsNWidgets(3));

    // Remove 'Audio' chip
    await tester.tap(find.byTooltip('Quitar Audio'));
    await tester.pumpAndSettle();
    expect(find.byType(Chip), findsNWidgets(2));
    expect(find.text('2 habilidades agregadas'), findsOneWidget);

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Completar Registro'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Completar Registro'));
    await tester.pumpAndSettle();

    expect(fakeRepo.lastParams, isNotNull);
    expect(fakeRepo.lastParams!.maritalStatus, 'free_union');
    expect(fakeRepo.lastParams!.status, 'inactive');
    expect(fakeRepo.lastParams!.skills, ['Guitarra', 'Canto']);
  });

  group('MemberRemoteDataSource status & endpoint routing', () {
    const sampleParams = RegisterMemberParams(
      firstName: 'Carlos',
      lastName: 'Gomez',
      email: 'carlos@example.com',
      churchId: 1,
      membershipDate: '2026-11-10',
      status: 'active',
      skills: ['Guitarra', 'Canto'],
    );

    test(
      'Uses /api/v1/public/member with status and skills when token is absent',
      () async {
        final client = MockClient((request) async {
          expect(request.url.path, '/api/v1/public/member');
          final payload = jsonDecode(request.body) as Map<String, dynamic>;
          expect(payload['status'], 'active');
          expect(payload['skills'], ['Guitarra', 'Canto']);
          return http.Response('{}', 201);
        });

        await MemberRemoteDataSource(client).registerMember(sampleParams);
      },
    );

    test('Uses /api/v1/members when authenticated token is provided', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/members');
        expect(request.headers['Authorization'], 'Bearer admin-token');
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(payload['status'], 'active');
        return http.Response('{}', 201);
      });

      await MemberRemoteDataSource(
        client,
      ).registerMember(sampleParams, token: 'admin-token');
    });

    test(
      'Falls back to /api/v1/public/member on 403 from /api/v1/members',
      () async {
        final paths = <String>[];
        final client = MockClient((request) async {
          paths.add(request.url.path);
          if (request.url.path == '/api/v1/members') {
            return http.Response('{"message":"Forbidden"}', 403);
          }
          return http.Response('{}', 201);
        });

        await MemberRemoteDataSource(
          client,
        ).registerMember(sampleParams, token: 'limited-token');

        expect(paths, ['/api/v1/members', '/api/v1/public/member']);
      },
    );

    test('Throws ServerFailure on 422 without falling back', () async {
      final paths = <String>[];
      final client = MockClient((request) async {
        paths.add(request.url.path);
        return http.Response('{"message":"El correo ya existe"}', 422);
      });

      await expectLater(
        () => MemberRemoteDataSource(
          client,
        ).registerMember(sampleParams, token: 'admin-token'),
        throwsA(isA<ServerFailure>()),
      );

      expect(paths, ['/api/v1/members']);
    });
  });
}
