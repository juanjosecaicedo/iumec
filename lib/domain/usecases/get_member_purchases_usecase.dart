import 'package:injectable/injectable.dart';
import '../entities/event_store/member_purchase.dart';
import '../repositories/event_store_repository.dart';

@lazySingleton
class GetMemberPurchasesUseCase {
  final EventStoreRepository _repository;
  const GetMemberPurchasesUseCase(this._repository);

  Future<List<MemberPurchase>> call(int memberId) => _repository.getPurchases(memberId);
}
