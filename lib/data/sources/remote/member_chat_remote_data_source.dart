import 'package:injectable/injectable.dart';
import '../../../domain/entities/member_chat_settings.dart';
import '../../../domain/entities/worship_chat_conversation.dart';
import '../../models/realtime_config_model.dart';
import '../../models/worship_chat_models.dart';
import 'worship_api.dart';

@lazySingleton
class MemberChatRemoteDataSource {
  final WorshipApi _api;
  const MemberChatRemoteDataSource(this._api);

  /// The app goes to the background: the member was last seen now.
  // Not `=> _api.post(…)`: that is a future of a map, and ignoring its error
  // with `catchError((_) {})` throws another one.
  Future<void> markSeen() async {
    await _api.post('chat/presence', body: const {});
  }

  Future<MemberChatSettings> getSettings() async {
    final json = await _api.get('chat/settings');
    final d = json['data'] is Map ? json['data'] as Map : json;
    return MemberChatSettings(
      directMessages: d['direct_messages'] == true,
      channels: d['channels'] == true,
      crossChurch: d['cross_church'] == true,
      realtime: RealtimeConfigModel.tryParse(d['realtime']),
    );
  }

  Future<WorshipChatConversation> startDirect(int memberId) async =>
      WorshipChatConversationModel.fromJson(
        await _api.post(
          'chat/conversations/direct',
          body: {'member_id': memberId},
        ),
      );

  Future<WorshipChatConversation> createChannel(
    String name, {
    int? teamId,
    List<int> memberIds = const [],
  }) async => WorshipChatConversationModel.fromJson(
    await _api.post(
      'chat/channels',
      body: {
        'name': name,
        if (teamId != null) 'team_id': teamId else 'member_ids': memberIds,
      },
    ),
  );

  Future<void> renameChannel(int conversationId, String name) async {
    await _api.patch('chat/channels/$conversationId', body: {'name': name});
  }

  Future<void> deleteChannel(int conversationId) async {
    await _api.delete('chat/channels/$conversationId');
  }
}
