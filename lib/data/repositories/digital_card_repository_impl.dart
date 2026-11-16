import 'package:injectable/injectable.dart';
import '../../domain/entities/member_card.dart';
import '../../domain/repositories/digital_card_repository.dart';
import '../sources/remote/digital_card_remote_data_source.dart';

@LazySingleton(as: DigitalCardRepository)
class DigitalCardRepositoryImpl implements DigitalCardRepository {
  final DigitalCardRemoteDataSource _remote;
  const DigitalCardRepositoryImpl(this._remote);

  @override
  Future<MemberCard> getDigitalCard({required int memberId}) =>
      _remote.getDigitalCard(memberId: memberId);
}
