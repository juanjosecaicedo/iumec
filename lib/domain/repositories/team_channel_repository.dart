import '../entities/channel_people.dart';

abstract class TeamChannelRepository {
  Future<ChannelPeople> getPeople(int conversationId);

  Future<TeamCandidatesPage> getCandidates(
    int teamId, {
    String search = '',
    int page = 1,
  });

  /// Returns the people who were not in the team yet.
  Future<List<ChannelPerson>> addMembers(int teamId, List<int> memberIds);

  Future<void> removeMember(int teamId, int memberId);
}
