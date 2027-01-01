import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/data/models/event_store_models.dart';
import 'package:iumec/design_system.dart';
import 'package:iumec/domain/entities/event_store/event_store.dart';
import 'package:iumec/domain/entities/event_store/member_purchase.dart';
import 'package:iumec/domain/entities/event_store/new_event_order.dart';
import 'package:iumec/domain/entities/member_profile.dart';
import 'package:iumec/domain/repositories/event_store_repository.dart';
import 'package:iumec/presentation/providers/member_lookup_session.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/screens/event_store/my_purchases_shell_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The store of an event, as the API sends it.
const storeJson = <String, dynamic>{
  'data': {
    'id': '1',
    'type': 'event_stores',
    'attributes': {
      'name': 'Mercancía del retiro',
      'order_deadline': '2027-01-17',
      'items': [
        {
          'id': 1, 'name': 'Camiseta del retiro', 'description': 'Algodón, con el lema del retiro al frente.', 'price': 35000,
          'image_url': null, 'is_low_stock': false,
          'variants': [
            {'id': 1, 'name': 'S', 'stock': 3},
            {'id': 2, 'name': 'M', 'stock': 0},
            {'id': 3, 'name': 'L', 'stock': 4},
          ],
        },
        {'id': 2, 'name': 'Termo metálico', 'description': null, 'price': 28000, 'image_url': null, 'is_low_stock': true,
          'variants': [{'id': 4, 'name': null, 'stock': 2}]},
        {'id': 3, 'name': 'Gorra', 'description': null, 'price': 25000, 'image_url': null, 'is_low_stock': false,
          'variants': [{'id': 5, 'name': null, 'stock': 0}]},
      ],
      'delivery_methods': [
        {'id': 1, 'type': 'pickup', 'name': 'Oficina de la iglesia', 'address': 'Carrera 4 # 8-20', 'instructions': 'Domingos de 8 a 11 a. m., con Diana', 'cost': 0},
        {'id': 2, 'type': 'shipping', 'name': 'Domicilio en Guachené', 'address': null, 'instructions': 'Llega entre 2 y 4 días', 'cost': 8000},
      ],
    },
  },
};

Map<String, dynamic> purchaseJson(String status, {int? orderId, num balance = 0}) => {
      'id': 'order-${orderId ?? status}',
      'type': 'member_purchases',
      'attributes': {
        'order_id': orderId, 'code': orderId == null ? null : 'R-48210', 'can_cancel': status == 'reserved', 'status': status,
        'event_title': 'Retiro de jóvenes', 'total': 70000, 'paid_amount': 30000, 'balance': balance,
        'delivery_type': orderId == null ? null : 'pickup', 'delivery_name': orderId == null ? null : 'Oficina de la iglesia',
        'delivery_address': orderId == null ? null : 'Carrera 4 # 8-20', 'delivery_instructions': null,
        'pickup_until': status == 'reserved' ? '2027-01-17' : null,
        'lines': [{'item_name': 'Camiseta del retiro', 'variant_name': 'L', 'quantity': 2, 'unit_price': 35000}],
      },
    };

class FakeEventStoreRepository implements EventStoreRepository {
  EventStore? store = EventStoreModels.store(storeJson);
  Failure? failure;
  NewEventOrder? sent;
  int? cancelled;
  final List<MemberPurchase> purchases = EventStoreModels.purchases({
    'data': [purchaseJson('reserved', orderId: 7), purchaseJson('debt', balance: 40000), purchaseJson('delivered')],
  });

  @override
  Future<EventStore?> getStore(int eventId, {int? memberId}) async => store;

  @override
  Future<MemberPurchase> createOrder(int memberId, NewEventOrder order) async {
    if (failure != null) throw failure!;
    sent = order;
    return EventStoreModels.purchase(purchaseJson('reserved', orderId: 7));
  }

  @override
  Future<List<MemberPurchase>> getPurchases(int memberId) async => purchases;

  @override
  Future<void> cancelOrder(int memberId, int orderId) async => cancelled = orderId;
}

class FakeMemberSession extends Fake with ChangeNotifier implements MemberSessionProvider {
  final bool identified;
  FakeMemberSession({this.identified = true});

  @override
  bool get initialized => true;
  @override
  bool get isIdentified => identified;
  @override
  SessionStatus get status => identified ? SessionStatus.identified : SessionStatus.idle;
  @override
  String? get error => null;
  @override
  String? get codeRequestedFor => null;
  @override
  MemberProfile? get profile => identified
      ? const MemberProfile(id: 1, firstName: 'Diana', lastName: 'Mina', fullName: 'Diana Mina', documentNumber: '1', phone: '3001234567')
      : null;
}

Future<void> pumpStore(WidgetTester tester, Widget child, {Size size = const Size(390, 844), ThemeData? theme}) => _pump(
      tester,
      Scaffold(appBar: AppBar(title: const Text('Evento')), body: ListView(padding: const EdgeInsets.all(16), children: [child])),
      size,
      theme,
    );

Future<void> pumpPurchases(WidgetTester tester, {Size size = const Size(390, 844), ThemeData? theme}) =>
    _pump(tester, const MyPurchasesShellScreen(), size, theme);

Future<void> _pump(WidgetTester tester, Widget home, Size size, ThemeData? theme) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ChangeNotifierProvider<MemberSessionProvider>.value(
    value: sl<MemberSessionProvider>(),
    child: MaterialApp(
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: theme ?? LuminaFaithDesignSystem.themeData,
      home: home,
    ),
  ));
  await tester.pumpAndSettle();
}
