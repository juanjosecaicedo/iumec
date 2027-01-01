import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/data/models/event_store_models.dart';
import 'package:iumec/domain/entities/event_store/event_store.dart';
import 'package:iumec/domain/entities/event_store/member_purchase.dart';
import 'package:iumec/domain/usecases/create_event_order_usecase.dart';
import 'package:iumec/domain/usecases/get_event_store_usecase.dart';
import 'package:iumec/presentation/providers/event_store_provider.dart';
import 'package:iumec/presentation/providers/member_purchases_provider.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/domain/usecases/cancel_event_order_usecase.dart';
import 'package:iumec/domain/usecases/get_member_purchases_usecase.dart';
import 'package:iumec/presentation/widgets/event_store/event_store_section.dart';
import 'package:material_ui/material_ui.dart';

import 'support/event_store_harness.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('es_CO');
  });
  setUp(sl.reset);
  tearDownAll(sl.reset);

  void register(FakeEventStoreRepository repository, {bool identified = true}) {
    sl
      ..registerSingleton<MemberSessionProvider>(FakeMemberSession(identified: identified))
      ..registerFactory(() => EventStoreProvider(GetEventStoreUseCase(repository), CreateEventOrderUseCase(repository)))
      ..registerFactory(() => MemberPurchasesProvider(GetMemberPurchasesUseCase(repository), CancelEventOrderUseCase(repository)));
  }

  test('an event without a store comes as null', () {
    expect(EventStoreModels.store({'data': null}), isNull);
  });

  test('the store lists sizes, stock and both kinds of delivery', () {
    final store = EventStoreModels.store(storeJson)!;
    expect(store.orderDeadline, DateTime(2027, 1, 17));
    expect(store.items.first.stock, 7);
    expect(store.items.first.hasOptions, isTrue);
    expect(store.items[1].hasOptions, isFalse);
    expect(store.deliveryMethods.map((m) => m.isShipping), [false, true]);
  });

  test('the cart never passes what is left, even when the stock drops', () async {
    final repository = FakeEventStoreRepository();
    final provider = EventStoreProvider(GetEventStoreUseCase(repository), CreateEventOrderUseCase(repository));
    await provider.load(1);
    final large = provider.store!.items.first.variants.last;
    provider.add(large, 99);
    expect(provider.units, 4);
    expect(provider.roomFor(large), 0);

    repository.store = EventStore(id: 1, items: [
      StoreItem(id: 1, name: 'Camiseta', price: 35000, variants: [StoreVariant(id: large.id, name: 'L', stock: 1)]),
    ]);
    await provider.load(1);
    expect(provider.units, 1);
    expect(provider.total, 35000);
  });

  testWidgets('choosing a size, picking it up and setting it aside ends with the code', (tester) async {
    final repository = FakeEventStoreRepository();
    register(repository);
    await pumpStore(tester, const EventStoreSection(eventId: 1));

    await tester.tap(find.text('Camiseta del retiro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('L'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Agregar uno'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(r'Agregar por $ 70.000'));
    await tester.pumpAndSettle();

    expect(find.text('Camiseta del retiro, L'), findsOneWidget);
    await tester.tap(find.text('Apartar'));
    await tester.pumpAndSettle();

    expect(find.text('R-48210'), findsOneWidget);
    expect(repository.sent!.deliveryMethodId, 1);
    expect(repository.sent!.lines.single.quantity, 2);
    expect(repository.sent!.address, isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Artículos'), findsOneWidget, reason: 'goes back to the event');
  });

  testWidgets('shipping asks for the address and adds its cost', (tester) async {
    final repository = FakeEventStoreRepository();
    register(repository);
    await pumpStore(tester, const EventStoreSection(eventId: 1));
    await tester.tap(find.text('Termo metálico'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(r'Agregar por $ 28.000'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Domicilio en Guachené'));
    await tester.tap(find.text('Domicilio en Guachené'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apartar'));
    await tester.pumpAndSettle();
    expect(repository.sent, isNull, reason: 'the address is missing');

    await tester.enterText(find.widgetWithText(TextFormField, 'Dirección'), 'Calle 5');
    await tester.tap(find.text('Apartar'));
    await tester.pumpAndSettle();
    expect(repository.sent!.address, 'Calle 5');
    expect(repository.sent!.phone, '3001234567');
  });

  testWidgets('when someone took the last units, the message of the API is shown', (tester) async {
    final repository = FakeEventStoreRepository()..failure = const ValidationFailure('Solo quedan 0 de Termo metálico.');
    register(repository);
    await pumpStore(tester, const EventStoreSection(eventId: 1));
    await tester.tap(find.text('Termo metálico'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(r'Agregar por $ 28.000'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apartar'));
    await tester.pumpAndSettle();
    expect(find.text('Solo quedan 0 de Termo metálico.'), findsOneWidget);
    expect(find.text('Lo que elegiste'), findsOneWidget);
  });

  testWidgets('a guest is asked for the document before setting anything aside', (tester) async {
    final repository = FakeEventStoreRepository();
    register(repository, identified: false);
    await pumpStore(tester, const EventStoreSection(eventId: 1));
    await tester.tap(find.text('Termo metálico'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(r'Agregar por $ 28.000'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apartar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('a nombre de quién'), findsOneWidget);
    expect(repository.sent, isNull);
  });

  testWidgets('an order is cancelled only after confirming', (tester) async {
    final repository = FakeEventStoreRepository();
    register(repository);
    await pumpPurchases(tester);

    expect(find.text('Por recibir o pagar'), findsOneWidget);
    expect(find.text(r'Debes $ 40.000'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repository.cancelled, isNull);
    await tester.tap(find.text('Sí, cancelar'));
    await tester.pumpAndSettle();
    expect(repository.cancelled, 7);
  });

  for (final size in const [Size(360, 740), Size(820, 1180), Size(1180, 820), Size(1440, 900)]) {
    testWidgets('every step fits at ${size.width.toInt()} px', (tester) async {
      final repository = FakeEventStoreRepository();
      register(repository);
      await pumpStore(tester, const EventStoreSection(eventId: 1), size: size);
      await tester.tap(find.text('Ver todos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Camiseta del retiro').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(r'Agregar por $ 35.000'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Domicilio en Guachené'));
      await tester.tap(find.text('Domicilio en Guachené'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(r'$ 43.000'), 120, scrollable: find.byType(Scrollable).last);
      expect(tester.takeException(), isNull);
      expect(repository.purchases.map((p) => p.status), contains(PurchaseStatus.debt));
    });
  }
}
