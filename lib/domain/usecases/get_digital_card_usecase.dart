import 'package:injectable/injectable.dart';
import '../entities/member_card.dart';
import '../repositories/digital_card_repository.dart';

@lazySingleton
class GetDigitalCardUseCase {
  final DigitalCardRepository _repository;
  const GetDigitalCardUseCase(this._repository);

  Future<MemberCard> call({required int memberId}) =>
      _repository.getDigitalCard(memberId: memberId);
}
