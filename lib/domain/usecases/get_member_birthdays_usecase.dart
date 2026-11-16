import 'package:injectable/injectable.dart';
import '../entities/member_birthday.dart';
import '../repositories/member_community_repository.dart';

@lazySingleton
class GetMemberBirthdaysUseCase {
  final MemberCommunityRepository _repository;
  const GetMemberBirthdaysUseCase(this._repository);

  Future<List<MemberBirthday>> call({required int memberId}) =>
      _repository.getBirthdays(memberId: memberId);
}
