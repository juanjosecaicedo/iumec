import 'package:injectable/injectable.dart';
import '../../../domain/entities/channel_people.dart';
import '../../../domain/entities/chat_people_target.dart';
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
    ChatPeopleTarget target, {
    String search = '',
    int page = 1,
  }) async {
    final query = {'page': '$page', if (search.isNotEmpty) 'search': search};
    final json = switch (target.kind) {
      ChatPeopleKind.team => await _api.get(
        'teams/${target.id}/candidates',
        query: query,
      ),
      ChatPeopleKind.channel => await _api.get(
        'chat/contacts',
        query: {...query, 'for': 'channel', 'conversation_id': '${target.id}'},
      ),
      ChatPeopleKind.direct => await _api.get(
        'chat/contacts',
        query: {...query, 'for': 'direct'},
      ),
      ChatPeopleKind.newChannel => await _api.get(
        'chat/contacts',
        query: {...query, 'for': 'channel'},
      ),
    };
    return ChannelPeopleModel.page(json);
  }

  Future<List<ChannelPerson>> addMembers(
    ChatPeopleTarget target,
    List<int> memberIds,
  ) async {
    final json = await _api.post(
      '${_peoplePath(target)}/members',
      body: {'member_ids': memberIds},
    );
    return ChannelPeopleModel.list(json['data']);
  }

  Future<void> removeMember(ChatPeopleTarget target, int memberId) async {
    await _api.delete('${_peoplePath(target)}/members/$memberId');
  }

  String _peoplePath(ChatPeopleTarget target) =>
      target.kind == ChatPeopleKind.team
      ? 'teams/${target.id}'
      : 'chat/channels/${target.id}';
}
