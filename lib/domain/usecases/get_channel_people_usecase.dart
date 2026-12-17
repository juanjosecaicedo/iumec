import 'package:injectable/injectable.dart';
import '../entities/channel_people.dart';
import '../repositories/team_channel_repository.dart';

@lazySingleton
class GetChannelPeopleUseCase {
  final TeamChannelRepository _repository;
  const GetChannelPeopleUseCase(this._repository);

  Future<ChannelPeople> call(int conversationId) =>
      _repository.getPeople(conversationId);
}
