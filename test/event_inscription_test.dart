import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/domain/entities/member_profile.dart';
import 'package:iumec/domain/entities/public_event.dart';
import 'package:iumec/presentation/providers/events_provider.dart';
import 'package:iumec/presentation/providers/member_lookup_session.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/widgets/events/inscription_bottom_sheet.dart';
import 'package:iumec/services/event_api_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class _Session extends ChangeNotifier implements MemberSessionProvider {
  _Session(this.profile);

  @override
  MemberProfile? profile;

  @override
  bool get isIdentified => profile != null;
  @override
  bool get initialized => true;
  @override
  SessionStatus get status =>
      isIdentified ? SessionStatus.identified : SessionStatus.idle;
  @override
  String? get error => null;
  @override
  String? get codeRequestedFor => null;
  @override
  Future<void> init() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late List<http.Request> requests;
  late EventsProvider provider;

  setUp(() {
    requests = [];
    provider = EventsProvider(EventApiService(MockClient((request) async {
      requests.add(request);
      return http.Response(jsonEncode({'message': 'rechazada'}), 422);
    })));
  });

  Future<void> openSheet(WidgetTester tester, MemberSessionProvider session) {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ChangeNotifierProvider.value(
          value: provider,
          child: InscriptionBottomSheet(
            event: PublicEvent.fromJson({'id': 5, 'title': 'Retiro'}),
            session: session,
          ),
        ),
      ),
    ));
  }

  Map<String, dynamic> sent() =>
      jsonDecode(requests.single.body) as Map<String, dynamic>;

  testWidgets('a signed-in member registers without typing a document',
      (tester) async {
    await openSheet(
      tester,
      _Session(const MemberProfile(
        id: 7,
        firstName: 'Ana',
        lastName: 'Perez',
        fullName: 'Ana Perez',
        documentNumber: '10000001',
      )),
    );

    expect(find.text('Ana Perez'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('inscription_member_confirm')));
    await tester.pumpAndSettle();

    expect(sent(), {'registrant_type': 'member', 'member_id': 7});
  });

  testWidgets('without a session a member is asked to sign in', (tester) async {
    await openSheet(tester, _Session(null));

    expect(find.byKey(const ValueKey('inscription_member_sign_in')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('inscription_member_confirm')),
        findsNothing);
  });

  testWidgets('guest details are sent with the names the API reads',
      (tester) async {
    await openSheet(tester, _Session(null));
    await tester.tap(find.byIcon(Icons.person_add_outlined));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    for (final (index, value)
        in ['Luis Gil', 'luis@example.com', '300', '555'].indexed) {
      await tester.enterText(fields.at(index), value);
    }
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(sent(), {
      'registrant_type': 'guest',
      'guest_name': 'Luis Gil',
      'guest_email': 'luis@example.com',
      'guest_phone': '300',
      'guest_document_id': '555',
    });
  });
}
