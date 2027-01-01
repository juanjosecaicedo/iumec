import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/event_store/cart_line.dart';
import '../../domain/entities/event_store/event_store.dart';
import '../../domain/entities/event_store/member_purchase.dart';
import '../../domain/entities/event_store/new_event_order.dart';
import '../../domain/usecases/create_event_order_usecase.dart';
import '../../domain/usecases/get_event_store_usecase.dart';

/// The store of one event and what the member is choosing from it.
@injectable
class EventStoreProvider extends ChangeNotifier {
  final GetEventStoreUseCase _getStore;
  final CreateEventOrderUseCase _createOrder;

  EventStoreProvider(this._getStore, this._createOrder);

  /// The API takes at most this many of each size in one order.
  static const maxPerLine = 20;

  EventStore? store;
  bool sending = false;
  ({int eventId, int? memberId})? _loaded;
  final Map<int, int> _quantities = {};
  bool _disposed = false;

  /// Never more than what is left, even if someone else takes some meanwhile.
  List<CartLine> get cart => [
        for (final item in store?.items ?? const <StoreItem>[])
          for (final variant in item.variants)
            if (min(_quantities[variant.id] ?? 0, variant.stock) case final quantity when quantity > 0)
              CartLine(item: item, variant: variant, quantity: quantity),
      ];

  int get units => cart.fold(0, (sum, line) => sum + line.quantity);
  double get total => cart.fold(0, (sum, line) => sum + line.total);

  /// How many more of [variant] can be added.
  int roomFor(StoreVariant variant) => max(0, min(variant.stock, maxPerLine) - (_quantities[variant.id] ?? 0));

  /// An event without a store, or no network, simply shows no items.
  Future<void> load(int eventId, {int? memberId}) async {
    _loaded = (eventId: eventId, memberId: memberId);
    try {
      store = await _getStore(eventId, memberId: memberId);
    } on Failure catch (failure) {
      debugPrint('[EventStoreProvider] ${failure.message}');
    }
    _notify();
  }

  void add(StoreVariant variant, int quantity) {
    _quantities[variant.id] = (_quantities[variant.id] ?? 0) + min(quantity, roomFor(variant));
    _notify();
  }

  void remove(StoreVariant variant) {
    _quantities.remove(variant.id);
    _notify();
  }

  /// Throws the [Failure] with Laravel's message, such as when someone took the last units.
  Future<MemberPurchase> order(int memberId, NewEventOrder order) async {
    sending = true;
    _notify();
    try {
      final purchase = await _createOrder(memberId, order);
      _quantities.clear();
      return purchase;
    } finally {
      sending = false;
      _notify();
      // The stock changed, whether the order went through or someone took the last units.
      if (_loaded case (:final eventId, :final memberId)) unawaited(load(eventId, memberId: memberId));
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
