import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/models/offering_model.dart';
import 'package:iumec/data/sources/remote/offering_remote_data_source.dart';

void main() {
  test('OfferingRemoteDataSource parses categories, checkout, and certificate',
      () async {
    final client = MockClient((req) async {
      if (req.url.path.endsWith('/categories')) {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': '1',
                'type': 'income_categories',
                'attributes': {
                  'name': 'Diezmos',
                  'description': 'Diezmo mensual',
                  'color': '#2A6C00',
                },
              },
            ],
          }),
          200,
        );
      }
      if (req.url.path.endsWith('/checkout')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': '10',
              'type': 'online_offerings',
              'attributes': {
                'checkout_url': 'https://checkout.stripe.com/pay/cs_test_123',
                'stripe_session_id': 'cs_test_123',
                'amount': 50000,
                'currency': 'COP',
                'status': 'pending',
              },
            },
          }),
          201,
        );
      }
      return http.Response(
        jsonEncode({
          'message': 'Certificado enviado',
          'data': {
            'year': 2026,
            'sent_to_email': 'j***@test.com',
            'sent_to_whatsapp': '***4567',
          },
        }),
        200,
      );
    });

    final ds = OfferingRemoteDataSource(client);
    final cats = await ds.getCategories(memberId: 7);
    expect(cats.single, isA<OfferingCategoryModel>());
    expect(cats.single.name, 'Diezmos');

    final checkout = await ds.createCheckout(
      memberId: 7,
      categoryId: 1,
      amount: 50000,
    );
    expect(checkout, isA<OfferingCheckoutResultModel>());
    expect(checkout.checkoutUrl, 'https://checkout.stripe.com/pay/cs_test_123');
    expect(checkout.stripeSessionId, 'cs_test_123');

    final cert = await ds.requestCertificate(memberId: 7, year: 2026);
    expect(cert, isA<CertificateRequestResultModel>());
    expect(cert.year, 2026);
    expect(cert.sentToEmail, 'j***@test.com');
    expect(cert.sentToWhatsapp, '***4567');
  });
}
