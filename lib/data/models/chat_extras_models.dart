import '../../domain/entities/chat_member_profile.dart';
import '../../domain/entities/chat_sticker.dart';
import 'worship_chat_models.dart';

int? _int(Object? raw) => raw is num ? raw.toInt() : int.tryParse('$raw');

String? _text(Object? raw) =>
    raw is String && raw.trim().isNotEmpty ? raw : null;

class ChatExtrasModels {
  static List<ChatStickerPack> packs(Map<String, dynamic> json) {
    final raw = json['data'];
    return [
      if (raw is List)
        for (final p in raw.whereType<Map>())
          ChatStickerPack(
            id: _int(p['id']) ?? 0,
            name: '${p['name'] ?? ''}',
            stickers: [
              if (p['stickers'] is List)
                for (final s in p['stickers'] as List)
                  ?WorshipChatMessageModel.sticker(s),
            ],
          ),
    ];
  }

  static ChatMemberProfile profile(Map<String, dynamic> json) {
    final d = json['data'] is Map ? json['data'] as Map : json;
    final teams = d['teams'];
    return ChatMemberProfile(
      id: _int(d['id']) ?? 0,
      name: '${d['name'] ?? ''}',
      avatarUrl: _text(d['avatar']),
      color: _text(d['color']),
      churchName: _text(d['church_name']),
      teams: [if (teams is List) for (final t in teams) '$t'],
      lastSeenAt: d['last_seen_at'] is String
          ? DateTime.tryParse(d['last_seen_at'] as String)?.toLocal()
          : null,
      isMe: d['is_me'] == true,
      canMessage: d['can_message'] == true,
    );
  }
}
