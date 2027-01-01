import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/event_store/member_purchase.dart';
import '../../domain/usecases/cancel_event_order_usecase.dart';
import '../../domain/usecases/get_member_purchases_usecase.dart';

/// "Mis apartados": what the member set aside or bought in the events.
@injectable
class MemberPurchasesProvider extends ChangeNotifier {
  final GetMemberPurchasesUseCase _getPurchases;
  final CancelEventOrderUseCase _cancelOrder;

  MemberPurchasesProvider(this._getPurchases, this._cancelOrder);

  /// Null until they arrive for the first time.
  List<MemberPurchase>? purchases;
  String? error;
  bool _disposed = false;

  List<MemberPurchase> withStatus(Set<PurchaseStatus> statuses) =>
      (purchases ?? const []).where((purchase) => statuses.contains(purchase.status)).toList();

  Future<void> load(int memberId) async {
    try {
      purchases = await _getPurchases(memberId);
      error = null;
    } on Failure catch (failure) {
      error = failure.message;
    }
    if (!_disposed) notifyListeners();
  }

  /// Throws the [Failure] when it was already handed over or cancelled.
  Future<void> cancel(int memberId, int orderId) async {
    try {
      await _cancelOrder(memberId, orderId);
    } finally {
      await load(memberId);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
