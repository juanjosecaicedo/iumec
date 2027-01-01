import 'chat_mention_model.dart';
import '../../core/utils/worship_date_format.dart';
import '../../domain/entities/chat_reaction.dart';
import '../../domain/entities/chat_sticker.dart';
import '../../domain/entities/worship_chat_attachment.dart';
import '../../domain/entities/worship_chat_conversation.dart';
import '../../domain/entities/worship_chat_message.dart';
import 'chat_poll_model.dart';
import '../../domain/entities/chat_poll.dart';

DateTime? _date(Object? raw) =>
    raw is String ? DateTime.tryParse(raw)?.toLocal() : null;

/// Church-local `2026-12-06 10:00:00` (or ISO) kept as the wall clock.
DateTime? _localDate(Object? raw) {
  if (raw is! String) return null;
  try {
    return parseWorshipDateTime(raw);
  } on FormatException {
    return null;
  }
}

int? _int(Object? raw) => raw is num ? raw.toInt() : int.tryParse('$raw');

String? _label(Object? raw) =>
    raw is String && raw.trim().isNotEmpty ? raw : null;

class WorshipChatMessageModel {
  /// Plain chat resource (not JSON:API). System notices have no sender.
  static WorshipChatMessage? tryFromJson(Map<String, dynamic> json) {
    final system = json['type'] == 'system';
    final sender = json['sender'];
    final attachments = json['attachments'];
    return WorshipChatMessage(
      id: _int(json['id']) ?? 0,
      senderType: sender is Map ? '${sender['type']}' : '',
      senderId: sender is Map ? _int(sender['id']) : null,
      senderName: sender is Map ? '${sender['name'] ?? ''}' : '',
      senderColor: sender is Map ? _label(sender['color']) : null,
      senderAvatarUrl: sender is Map ? _label(sender['avatar']) : null,
      body: (json['body'] as String?) ?? '',
      hasAttachment: attachments is List && attachments.isNotEmpty,
      createdAt: _date(json['created_at']) ?? DateTime.now(),
      senderLabel: system ? null : _label(json['sender_label']),
      isSystem: system,
      quote: _quote(json['reply_to']),
      attachments: _attachments(attachments),
      isDeleted: json['is_deleted'] == true,
      canDeleteForEveryone: json['can_delete_for_everyone'] == true,
      editedAt: _date(json['edited_at']),
      canEdit: json['can_edit'] == true,
      sticker: json['type'] == 'sticker' ? _sticker(json['metadata']) : null,
      reactions: reactions(json['reactions']),
      // A summary (latest message of a chat) may come without its options.
      poll: ChatPollModel.poll(json['poll']) ??
          (json['type'] == 'poll'
              ? ChatPoll(id: 0, question: (json['body'] as String?) ?? '', allowsMultiple: false, options: const [])
              : null),
      mentions: ChatMentionModel.list(json['mentions']),
    );
  }

  /// The reactions of a message, as the API and the WebSocket send them.
  static List<ChatReaction> reactions(Object? raw) => [
    if (raw is List)
      for (final r in raw.whereType<Map>())
        if (_label(r['emoji']) != null)
          ChatReaction(
            emoji: '${r['emoji']}',
            senderType: '${r['type'] ?? 'member'}',
            senderId: _int(r['id']) ?? 0,
            name: '${r['name'] ?? ''}',
            avatarUrl: _label(r['avatar']),
            color: _label(r['color']),
          ),
  ];

  static ChatSticker? _sticker(Object? metadata) =>
      metadata is Map ? sticker(metadata['sticker']) : null;

  /// A sticker as the API sends it, or null when it is not one.
  static ChatSticker? sticker(Object? raw) {
    if (raw is! Map) return null;
    final url = _label(raw['url']);
    if (url == null) return null;
    return ChatSticker(
      id: _int(raw['id']) ?? 0,
      name: '${raw['name'] ?? ''}',
      url: url,
    );
  }

  static List<WorshipChatAttachment> _attachments(Object? raw) => [
    if (raw is List)
      for (final a in raw.whereType<Map>())
        WorshipChatAttachment(
          id: _int(a['id']) ?? 0,
          fileName: '${a['file_name'] ?? ''}',
          fileSize: _int(a['file_size']) ?? 0,
          fileType: '${a['file_type'] ?? 'document'}',
          url: '${a['url'] ?? ''}',
        ),
  ];

  static WorshipChatQuote? _quote(Object? raw) {
    if (raw is! Map) return null;
    final sender = raw['sender'];
    return WorshipChatQuote(
      id: _int(raw['id']),
      senderName: sender is Map ? '${sender['name'] ?? ''}' : '',
      body: '${raw['body'] ?? ''}',
      isDeleted: raw['is_deleted'] == true,
      stickerUrl: sticker(raw['sticker'])?.url,
    );
  }

  static WorshipChatMessagesPage page(Map<String, dynamic> json, int perPage) {
    final raw = json['data'];
    final items = <WorshipChatMessage>[
      if (raw is List)
        for (final e in raw.whereType<Map<String, dynamic>>()) ?tryFromJson(e),
    ];
    final count = raw is List ? raw.length : 0;
    return WorshipChatMessagesPage(items, hasMore: count >= perPage);
  }
}

class WorshipChatConversationModel {
  static WorshipChatConversation fromJson(Map<String, dynamic> json) {
    final d = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final latest = d['latest_message'];
    final other = d['other_member'];
    return WorshipChatConversation(
      id: _int(d['id']) ?? 0,
      name: d['name'] as String?,
      unreadCount: _int(d['unread_count']) ?? 0,
      unreadMentions: _int(d['unread_mentions']) ?? 0,
      lastMessageAt: _date(d['last_message_at']),
      latestMessage: latest is Map<String, dynamic>
          ? WorshipChatMessageModel.tryFromJson(latest)
          : null,
      subject: _subject(d['subject']),
      viewerLabel: _label(d['viewer_label']),
      type: _label(d['type']) ?? 'subject',
      teamId: _int(d['team_id']),
      canManage: d['can_manage'] == true,
      avatarColor: other is Map ? _label(other['color']) : null,
      otherMemberId: other is Map ? _int(other['id']) : null,
      otherLastSeenAt: other is Map ? _date(other['last_seen_at']) : null,
      avatarUrl: other is Map
          ? _label(other['avatar'])
          : _label(d['photo_url']),
      photoUrl: _label(d['photo_url']),
      canChangePhoto: d['can_change_photo'] == true,
    );
  }

  static WorshipChatSubject? _subject(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final meta = raw['meta'];
    final startsAt = meta is Map ? _localDate(meta['starts_at']) : null;
    return WorshipChatSubject(
      type: '${raw['type']}',
      id: _int(raw['id']) ?? 0,
      meta: meta is Map && (startsAt != null || raw['type'] == 'team')
          ? WorshipChatSubjectMeta(
              startsAt: startsAt,
              peopleCount: _int(meta['people_count']) ?? 0,
              churchName: _label(meta['church_name']),
            )
          : null,
    );
  }

  static List<WorshipChatConversation> list(Map<String, dynamic> json) {
    final raw = json['data'];
    return [
      if (raw is List)
        for (final e in raw.whereType<Map<String, dynamic>>()) fromJson(e),
    ];
  }
}
