import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/core/l10n/app_localization_delegates.dart';
import 'package:iumec/data/sources/remote/member_remote_data_source.dart';
import 'package:iumec/domain/entities/app_config.dart';
import 'package:iumec/domain/entities/church.dart';
import 'package:iumec/domain/entities/church_page.dart';
import 'package:iumec/domain/entities/register_member_params.dart';
import 'package:iumec/domain/repositories/member_repository.dart';
import 'package:iumec/domain/usecases/get_churches_paged_usecase.dart';
import 'package:iumec/domain/usecases/get_app_config_usecase.dart';
import 'package:iumec/domain/usecases/register_member_usecase.dart';
import 'package:iumec/presentation/providers/app_config_provider.dart';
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

class _FakeGetAppConfigUseCase implements GetAppConfigUseCase {
  final AppConfig config;

  _FakeGetAppConfigUseCase(this.config);

  @override
  Future<AppConfig> call() async => config;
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

  final nextBtn = find.byKey(const ValueKey('btn_registration_next'));

  Future<void> tapNext(WidgetTester tester) async {
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> pickToday(WidgetTester tester, String fieldKey) async {
    await tapVisible(tester, find.byKey(ValueKey(fieldKey)));
    // The picker's confirm label in the app's language ("Aceptar").
    final ok = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    ).okButtonLabel;
    await tester.tap(find.text(ok));
    await tester.pumpAndSettle();
  }

  /// The app as members see it by default: in Spanish, with its delegates.
  Widget spanishApp(Widget home, {bool requireBaptism = false}) =>
      ChangeNotifierProvider(
        create: (_) => AppConfigProvider(
          _FakeGetAppConfigUseCase(
            AppConfig(membershipRequireBaptism: requireBaptism),
          ),
        )..load(),
        child: MaterialApp(
          locale: const Locale('es'),
          supportedLocales: const [Locale('es'), Locale('en')],
          localizationsDelegates: appLocalizationDelegates,
          home: home,
        ),
      );

  /// Fills steps 1–5 (name → church) with valid data.
  Future<void> completeFirstSteps(
    WidgetTester tester, {
    String marital = 'Soltero/a',
  }) async {
    await tester.tap(find.byKey(const ValueKey('btn_registration_start')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('field_first_name')), 'Ana');
    await tester.enterText(find.byKey(const ValueKey('field_last_name')), 'Ruiz');
    await tapNext(tester);
    await tapVisible(tester, find.text('Cédula de ciudadanía'));
    await tester.enterText(find.byKey(const ValueKey('field_doc_number')), '987654');
    await pickToday(tester, 'field_birth_date');
    await tapNext(tester);
    await tapVisible(tester, find.byKey(const ValueKey('gender_female')));
    await tapVisible(tester, find.text(marital));
    await tapNext(tester);
    await tester.enterText(find.byKey(const ValueKey('field_email')), 'ana@example.com');
    await tester.enterText(find.byKey(const ValueKey('field_phone')), '3001112233');
    await tapNext(tester);
    await tapVisible(tester, find.text('IUMEC Central'));
    await tapNext(tester);
  }

  testWidgets(
    'Registration onboarding validates every step before advancing',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        spanishApp(
          ChangeNotifierProvider(
            create: (_) => sl<RegistrationProvider>(),
            child: const RegistrationScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Welcome
      expect(find.text('Te damos la bienvenida a la familia IUMEC'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('btn_registration_start')));
      await tester.pumpAndSettle();

      // Step 1: names are required
      expect(find.text('¿Cómo te llamas?'), findsOneWidget);
      expect(find.text('Paso 1 de 7'), findsOneWidget);
      await tapNext(tester);
      expect(find.text('Requerido'), findsNWidgets(2));
      await tester.enterText(find.byKey(const ValueKey('field_first_name')), 'Carlos');
      await tester.enterText(find.byKey(const ValueKey('field_last_name')), 'Gomez');
      await tapNext(tester);

      // Step 2: document type, number and birth date are required
      expect(find.text('Tu identificación'), findsOneWidget);
      await tapNext(tester);
      expect(find.text('Selecciona el tipo de documento'), findsOneWidget);
      expect(find.text('Requerido'), findsNWidgets(2));
      await tapVisible(tester, find.text('Cédula de ciudadanía'));
      await tester.enterText(find.byKey(const ValueKey('field_doc_number')), '1020304050');
      await pickToday(tester, 'field_birth_date');
      expect(find.text('Requerido'), findsNothing);
      await tapNext(tester);

      // Step 3: gender and marital status are required
      expect(find.text('Cuéntanos sobre ti'), findsOneWidget);
      await tapNext(tester);
      expect(find.text('Selecciona tu estado civil'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('gender_male')));
      await tapVisible(tester, find.text('Soltero/a'));
      await tapNext(tester);

      // Step 4: email and phone are required
      expect(find.text('¿Cómo te contactamos?'), findsOneWidget);
      await tapNext(tester);
      expect(find.text('El correo es requerido'), findsOneWidget);
      expect(find.text('El teléfono es requerido'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('field_email')), 'carlos@example.com');
      await tester.enterText(find.byKey(const ValueKey('field_phone')), '3001234567');
      await tapNext(tester);

      // Step 5: a church must be selected
      expect(find.text('Elige tu sede'), findsOneWidget);
      await tapNext(tester);
      expect(find.text('Selecciona tu iglesia'), findsOneWidget);
      await tapVisible(tester, find.text('IUMEC Central'));
      expect(find.text('Selecciona tu iglesia'), findsNothing);
      await tapNext(tester);

      // Step 6: toggles reveal their date fields
      expect(find.text('Tu caminar con Dios'), findsOneWidget);
      await tapVisible(tester, find.text('He tomado una decisión por Cristo'));
      // The label reads "Fecha de la decisión (opcional)": match the field.
      expect(find.byKey(const ValueKey('field_decision_date')), findsOneWidget);
      await tapVisible(tester, find.text('He sido bautizado/a en agua'));
      expect(find.byKey(const ValueKey('field_baptism_date')), findsOneWidget);

      // Back returns to the previous step keeping the selection
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();
      expect(find.text('Elige tu sede'), findsOneWidget);
      expect(find.text('Selecciona tu iglesia'), findsNothing);
    },
  );

  testWidgets('Baptism is required only when membership setting enables it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      spanishApp(
        ChangeNotifierProvider(
          create: (_) => sl<RegistrationProvider>(),
          child: const RegistrationScreen(),
        ),
        requireBaptism: true,
      ),
    );
    await tester.pumpAndSettle();
    await completeFirstSteps(tester);

    expect(find.text('Bautismo · Requerido'), findsOneWidget);
    await tapNext(tester);
    expect(find.text('Requerido'), findsOneWidget);
    expect(find.text('Tu caminar con Dios'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('toggle_baptized')));
    await tapNext(tester);
    expect(find.text('Tus dones y talentos'), findsOneWidget);
  });

  testWidgets('Onboarding submits selected status, marital status and skills', (
    WidgetTester tester,
  ) async {
    final fakeRepo = _FakeMemberRepository();
    final testProvider = RegistrationProvider(RegisterMemberUseCase(fakeRepo));

    await tester.pumpWidget(
      spanishApp(
        ChangeNotifierProvider<RegistrationProvider>.value(
          value: testProvider,
          child: const RegistrationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await completeFirstSteps(tester, marital: 'Unión libre');

    // Step 6: change status to Inactivo
    await tapVisible(tester, find.byKey(const ValueKey('status_inactive')));
    await tapNext(tester);

    // Step 7: skills (dedupe + remove) and submit
    final skillsField = find.byKey(const ValueKey('field_skills_input'));
    await tester.enterText(skillsField, 'Guitarra');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.enterText(skillsField, 'guitarra');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(Chip), findsOneWidget);
    await tester.enterText(skillsField, 'Canto');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.enterText(skillsField, 'Audio');
    await tapVisible(tester, find.byKey(const ValueKey('btn_add_skill')));
    expect(find.byType(Chip), findsNWidgets(3));
    await tapVisible(tester, find.byTooltip('Quitar Audio'));
    expect(find.byType(Chip), findsNWidgets(2));

    expect(find.text('Completar registro'), findsOneWidget);
    await tapNext(tester);

    expect(fakeRepo.lastParams, isNotNull);
    expect(fakeRepo.lastParams!.maritalStatus, 'free_union');
    expect(fakeRepo.lastParams!.gender, 'female');
    expect(fakeRepo.lastParams!.documentType, 'national_id');
    expect(fakeRepo.lastParams!.churchId, 1);
    expect(fakeRepo.lastParams!.status, 'inactive');
    expect(fakeRepo.lastParams!.skills, ['Guitarra', 'Canto']);
    expect(find.text('¡Ya eres parte de la familia!'), findsOneWidget);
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
