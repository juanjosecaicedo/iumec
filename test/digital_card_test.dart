import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/models/member_card_model.dart';
import 'package:iumec/data/sources/remote/digital_card_remote_data_source.dart';
import 'package:iumec/presentation/widgets/digital_card/digital_card_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() {
  test('MemberCardModel and DigitalCardRemoteDataSource parse JSON:API',
      () async {
    final client = MockClient((req) async {
      expect(req.url.path, '/api/v1/public/member/digital-card');
      expect(req.url.queryParameters['member_id'], '15');
      return http.Response(
        jsonEncode({
          'data': {
            'id': '4',
            'type': 'member_cards',
            'attributes': {
              'card_code': 'IUMEC-0004',
              'qr_token': 'signed.hmac.token',
              'expires_in_seconds': 300,
              'is_active': true,
              'church': {'id': 2, 'name': 'IUMEC Norte'},
              'member': {
                'id': 15,
                'full_name': 'Pedro Ruiz',
                'document_number': '1098765432',
                'is_pastor': false,
                'baptized': true,
              },
            },
          },
        }),
        200,
      );
    });

    final ds = DigitalCardRemoteDataSource(client);
    final card = await ds.getDigitalCard(memberId: 15);
    expect(card, isA<MemberCardModel>());
    expect(card.cardCode, 'IUMEC-0004');
    expect(card.qrToken, 'signed.hmac.token');
    expect(card.expiresInSeconds, 300);
    expect(card.churchName, 'IUMEC Norte');
    expect(card.memberFullName, 'Pedro Ruiz');
  });

  testWidgets('DigitalCardView renders QR, card code and countdown',
      (tester) async {
    const card = MemberCardModel(
      id: 4,
      cardCode: 'IUMEC-0004',
      qrToken: 'signed.hmac.token',
      expiresInSeconds: 300,
      churchId: 2,
      churchName: 'IUMEC Norte',
      memberId: 15,
      memberFullName: 'Pedro Ruiz',
      documentNumber: '1098765432',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DigitalCardView(card: card, secondsRemaining: 125),
        ),
      ),
    );

    expect(find.text('IUMEC-0004'), findsOneWidget);
    expect(find.text('Pedro Ruiz'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.textContaining('02:05'), findsOneWidget);
  });
}
