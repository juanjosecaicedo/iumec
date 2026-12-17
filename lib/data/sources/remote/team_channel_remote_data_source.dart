import 'package:injectable/injectable.dart';
import '../../../domain/entities/channel_people.dart';
import '../../models/channel_people_models.dart';
import 'worship_api.dart';

@lazySingleton
class TeamChannelRemoteDataSource {
  final WorshipApi _api;
  const TeamChannelRemoteDataSource(this._api);

  Future<ChannelPeople> getPeople(int conversationId) async =>
      ChannelPeopleModel.fromJson(
        await _api.get('chat/conversations/$conversationId/people'),
      );

  Future<TeamCandidatesPage> getCandidates(
    int teamId, {
    String search = '',
    int page = 1,
  }) async => ChannelPeopleModel.page(
    await _api.get(
      'teams/$teamId/candidates',
      query: {'page': '$page', if (search.isNotEmpty) 'search': search},
    ),
  );

  Future<List<ChannelPerson>> addMembers(
    int teamId,
    List<int> memberIds,
  ) async {
    final json = await _api.post(
      'teams/$teamId/members',
      body: {'member_ids': memberIds},
    );
    return ChannelPeopleModel.list(json['data']);
  }

  Future<void> removeMember(int teamId, int memberId) async {
    await _api.delete('teams/$teamId/members/$memberId');
  }
}
