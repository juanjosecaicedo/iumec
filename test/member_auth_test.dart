import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:iumec/core/constants/api_constants.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/core/network/app_http_client.dart';
import 'package:iumec/core/services/push_notification_service.dart';
import 'package:iumec/core/utils/member_token_storage.dart';
import 'package:iumec/data/repositories/member_auth_repository_impl.dart';
import 'package:iumec/data/sources/remote/member_auth_remote_data_source.dart';
import 'package:iumec/presentation/providers/member_lookup_session.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/screens/document_lookup_screen.dart';
import 'package:iumec/presentation/widgets/login/login_actions.dart';
import 'package:iumec/domain/entities/member_settings.dart';
import 'package:iumec/presentation/widgets/member_settings/member_contact_fields.dart';
import 'package:iumec/presentation/widgets/member_settings/member_profile_form_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePush implements PushNotificationService {
  final calls = <String>[];

  @override
  Future<void> syncMemberId(int? memberId) async =>
      calls.add('sync $memberId');

  @override
  Future<void> unregisterCurrentToken() async => calls.add('unregister');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Behaves like the API: one document, one code, one token.
class _FakeApi {
  final requests = <http.Request>[];
  bool tokenRevoked = false;

  Future<http.Response> handle(http.Request request) async {
    requests.add(request);
    final body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;

    switch (request.url.path.replaceFirst('/api/v1/public/', '')) {
      case 'member/auth/request-code':
        return _json({'data': {'challenge_id': 'challenge-1'}});
      case 'member/auth/verify-code':
        if (body['challenge_id'] != 'challenge-1' || body['code'] != '123456') {
          return _json({'message': 'El código no es válido o ya venció.'}, 422);
        }
        return _json({
          'data': {
            'token': 'member-token',
            'member': {
              'id': '7',
              'attributes': {
                'id': 7,
                'first_name': 'Ana',
                'last_name': 'Perez',
                'full_name': 'Ana Perez',
                'document_number': '10000001',
                'church_id': 3,
                'church': {'id': 3, 'name': 'Central', 'latitude': 3.4},
              },
            },
          },
        });
      case 'member/auth/logout':
        return _json({'message': 'ok'});
      default:
        return _json({'data': []}, tokenRevoked ? 401 : 200);
    }
  }

  http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
        utf8.encode(jsonEncode(body)),
        status,
        headers: {'content-type': 'application/json'},
      );
}

/// The code screens are designed for a phone held upright.
void _usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeApi api;
  late _FakePush push;
  late MemberTokenStorage tokens;
  late AppHttpClient client;
  late MemberSessionProvider session;

  setUp(() {
    // The HTTP client asks for device details; unanswered, that call never
    // completes inside widget tests.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/device_info'),
      (_) async => throw PlatformException(code: 'unavailable'),
    );
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    api = _FakeApi();
    push = _FakePush();
    tokens = MemberTokenStorage();
    client = AppHttpClient(MockClient(api.handle), tokens);
    session = MemberSessionProvider(
      MemberAuthRepositoryImpl(MemberAuthRemoteDataSource(client)),
      tokens,
      push,
    );
  });

  Future<void> signIn() async {
    await session.init();
    await session.lookup('10000001');
    await session.verifyCode('123456');
  }

  Future<String?> authorizationSentTo(String url,
      {Map<String, String>? headers}) async {
    await client.get(Uri.parse(url), headers: headers);
    return api.requests.last.headers['Authorization'];
  }

  const profileUrl = '${ApiConstants.baseUrl}/api/v1/public/member/profile';

  test('the document alone does not identify the member', () async {
    await session.init();
    await session.lookup('10000001');

    expect(session.status, SessionStatus.awaitingCode);
    expect(session.isIdentified, isFalse);
    expect(await tokens.read(), isNull);
  });

  test('a wrong code keeps asking and explains why', () async {
    await session.init();
    await session.lookup('10000001');
    await session.verifyCode('000000');

    expect(session.status, SessionStatus.awaitingCode);
    expect(session.error, 'El código no es válido o ya venció.');
    expect(session.isIdentified, isFalse);
  });

  test('the right code signs the member in and stores the token', () async {
    await signIn();

    expect(session.status, SessionStatus.identified);
    expect(session.profile!.id, 7);
    expect(session.profile!.churchName, 'Central');
    expect(session.profile!.churchLatitude, 3.4);
    expect(await tokens.read(), 'member-token');
    expect(push.calls.last, 'sync 7');
  });

  test('the member token goes only to the public API of our server', () async {
    await signIn();

    expect(await authorizationSentTo(profileUrl), 'Bearer member-token');
    expect(await authorizationSentTo('${ApiConstants.baseUrl}/api/v1/me'), isNull);
    expect(await authorizationSentTo('https://example.com/api/v1/public/x'), isNull);
    expect(
      await authorizationSentTo(profileUrl,
          headers: {'Authorization': 'Bearer staff'}),
      'Bearer staff',
    );
  });

  test('a rejected token closes the session', () async {
    await signIn();
    api.tokenRevoked = true;

    await client.get(Uri.parse(profileUrl));
    await pumpEventQueue();

    expect(session.isIdentified, isFalse);
    expect(await tokens.read(), isNull);
  });

  test('a profile saved by the old app has to be verified again', () async {
    SharedPreferences.setMockInitialValues({
      'member_session_profile': jsonEncode({'id': 7, 'first_name': 'Ana'}),
    });

    await session.init();

    expect(session.isIdentified, isFalse);
  });

  test('a verified session survives restarting the app', () async {
    await signIn();
    final restarted = MemberSessionProvider(
      MemberAuthRepositoryImpl(MemberAuthRemoteDataSource(client)),
      tokens,
      push,
    );

    await restarted.init();

    expect(restarted.profile!.id, 7);
  });

  test('signing out unlinks the device before revoking the token', () async {
    await signIn();
    push.calls.clear();

    await session.clearSession();

    expect(push.calls, ['unregister', 'sync null']);
    final logout = api.requests.last;
    expect(logout.url.path, '/api/v1/public/member/auth/logout');
    expect(logout.headers['Authorization'], 'Bearer member-token');
    expect(await tokens.read(), isNull);
    expect(session.isIdentified, isFalse);
  });

  testWidgets('a person signs in with their document and the emailed code',
      (tester) async {
    _usePhoneScreen(tester);
    var signedIn = false;
    await session.init();
    await tester.pumpWidget(MaterialApp(
      home: DocumentLookupScreen(
        session: session,
        title: 'Mis citas',
        subtitle: 'Identifícate',
        onIdentified: () => signedIn = true,
      ),
    ));

    await tester.enterText(find.byType(TextField), '10000001');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('otp_code_field')), findsOneWidget);

    await tester.enterText(
        find.byKey(const ValueKey('otp_code_field')), '000000');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('otp_submit')));
    await tester.pumpAndSettle();
    expect(find.text('El código no es válido o ya venció.'), findsOneWidget);
    expect(signedIn, isFalse);

    await tester.enterText(
        find.byKey(const ValueKey('otp_code_field')), '123456');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('otp_submit')));
    await tester.pumpAndSettle();
    expect(signedIn, isTrue);
    expect(session.isIdentified, isTrue);
  });

  testWidgets('a new code can be asked for only after a minute',
      (tester) async {
    _usePhoneScreen(tester);
    await session.init();
    await session.lookup('10000001');
    await tester.pumpWidget(MaterialApp(
      home: DocumentLookupScreen(
          session: session, title: 'Mis citas', subtitle: 'Identifícate'),
    ));
    final resend = find.byKey(const ValueKey('member_code_resend'));
    int codeRequests() => api.requests
        .where((r) => r.url.path.endsWith('request-code'))
        .length;

    await tester.tap(resend, warnIfMissed: false);
    await tester.pump();
    expect(codeRequests(), 1);

    await tester.pump(const Duration(seconds: 61));
    await tester.tap(resend);
    await tester.pumpAndSettle();
    expect(codeRequests(), 2);
  });

  testWidgets('email and phone change only through a code, not the form',
      (tester) async {
    const profile = MemberFullProfile(
      id: 1,
      firstName: 'Ana',
      lastName: 'Gómez',
      fullName: 'Ana Gómez',
      documentNumber: '1',
      email: 'ana@example.com',
      phone: '300',
      churchName: 'IUMEC',
      preferences: MemberPreferences(),
    );
    final form = MemberProfileFormController(profile);
    addTearDown(form.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: MemberContactFields(profile: profile, form: form),
        ),
      ),
    ));

    expect(find.descendant(
      of: find.byKey(const ValueKey('profile_email')),
      matching: find.byType(TextField),
    ), findsNothing);
    expect(find.text('ana@example.com'), findsOneWidget);
    for (final key in ['profile_email', 'profile_phone']) {
      expect(find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(TextButton),
      ), findsOneWidget);
    }
    expect(
      tester.widget<TextField>(find.byKey(const ValueKey('profile_address'))).readOnly,
      isFalse,
    );
  });

  group('sign-in from the main login screen', () {
    setUp(() async {
      await sl.reset();
      sl.registerSingleton<MemberSessionProvider>(session);
    });
    tearDown(sl.reset);

    Future<Future<String?>> start(WidgetTester tester) async {
      _usePhoneScreen(tester);
      await session.init();
      late BuildContext screen;
      await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (context) {
          screen = context;
          return const Scaffold(body: Text('inicio'));
        }),
      ));
      // A second route, so a successful sign-in has a screen to close.
      Navigator.of(screen).push(MaterialPageRoute<void>(
        builder: (context) {
          screen = context;
          return const Scaffold(body: Text('login'));
        },
      ));
      await tester.pumpAndSettle();
      final result = lookupMemberLogin(screen, doc: '10000001');
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('asks for the code and closes the login when it is right',
        (tester) async {
      final result = await start(tester);

      await tester.enterText(
          find.byKey(const ValueKey('otp_code_field')), '123456');
      await tester.pump();
    await tester.tap(find.byKey(const ValueKey('otp_submit')));
      await tester.pumpAndSettle();

      expect(await result, isNull);
      expect(session.isIdentified, isTrue);
      expect(find.text('inicio'), findsOneWidget);
    });

    testWidgets('going back from the code abandons the attempt',
        (tester) async {
      final result = await start(tester);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      expect(await result, isNull);
      expect(session.codeRequestedFor, isNull);
      expect(find.text('login'), findsOneWidget);
    });
  });
}
