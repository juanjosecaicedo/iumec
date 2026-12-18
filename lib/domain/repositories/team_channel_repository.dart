import '../entities/channel_people.dart';
import '../entities/chat_people_target.dart';

abstract class TeamChannelRepository {
  Future<ChannelPeople> getPeople(int conversationId);

  /// People who can be added, or written to, for [target].
  Future<TeamCandidatesPage> getCandidates(
    ChatPeopleTarget target, {
    String search = '',
    int page = 1,
  });

  /// Returns the people who were not in yet.
  Future<List<ChannelPerson>> addMembers(
    ChatPeopleTarget target,
    List<int> memberIds,
  );

  /// Taking oneself out of a channel is leaving it.
  Future<void> removeMember(ChatPeopleTarget target, int memberId);
}
