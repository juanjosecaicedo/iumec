import 'chat_mention.dart';
import 'chat_poll.dart';
import 'chat_reaction.dart';
import 'chat_sticker.dart';
import 'worship_chat_attachment.dart';
import 'worship_upload.dart';

enum WorshipChatMessageStatus { sent, sending, failed }

/// The message another one answers, shortened.
class WorshipChatQuote {
  final int? id;
  final String senderName;
  final String body;
  final bool isDeleted;

  /// The quoted message is a sticker: its image, shown small.
  final String? stickerUrl;

  const WorshipChatQuote({
    this.id,
    required this.senderName,
    required this.body,
    this.isDeleted = false,
    this.stickerUrl,
  });
}

class WorshipChatMessage {
  final int id;
  final String senderType;
  final int? senderId;
  final String senderName;

  /// The sender's own color as the API sends it ("#3b82f6"), or null.
  final String? senderColor;

  /// The sender's photo or pack avatar, or null to show initials.
  final String? senderAvatarUrl;
  final String body;
  final bool hasAttachment;
  final DateTime createdAt;
  final WorshipChatMessageStatus status;

  /// Short tag beside the sender's name ("Programa"); null if none.
  final String? senderLabel;

  /// An automatic notice ("Lucía rechazó Coros"), with no sender.
  final bool isSystem;
  final WorshipChatQuote? quote;
  final List<WorshipChatAttachment> attachments;

  /// Files of a message still being sent, kept to show them and to retry.
  final List<WorshipUpload> pendingFiles;

  /// Deleted for everyone: only the notice remains.
  final bool isDeleted;

  /// The member sent it less than 48 hours ago.
  final bool canDeleteForEveryone;

  /// When its sender last changed the text, to show "Edited"; null if never.
  final DateTime? editedAt;

  /// The API lets the member change its text (theirs, with text, recent).
  final bool canEdit;

  /// A sticker sent on its own, shown big and with no bubble.
  final ChatSticker? sticker;

  /// Who reacted and with what; one emoji per person.
  final List<ChatReaction> reactions;

  /// The poll, when the message is one (its body is the question).
  final ChatPoll? poll;

  /// People mentioned with @ (group chats), marked in the text.
  final List<ChatMention> mentions;

  /// How long its sender may still change the text, as in WhatsApp.
  static const editWindow = Duration(minutes: 15);

  const WorshipChatMessage({
    required this.id,
    required this.senderType,
    required this.senderId,
    required this.senderName,
    this.senderColor,
    this.senderAvatarUrl,
    required this.body,
    required this.hasAttachment,
    required this.createdAt,
    this.status = WorshipChatMessageStatus.sent,
    this.senderLabel,
    this.isSystem = false,
    this.quote,
    this.attachments = const [],
    this.pendingFiles = const [],
    this.isDeleted = false,
    this.canDeleteForEveryone = false,
    this.editedAt,
    this.canEdit = false,
    this.sticker,
    this.reactions = const [],
    this.poll,
    this.mentions = const [],
  });

  /// Whether the member may still change the text right now.
  bool editableAt(DateTime now) =>
      canEdit && !isDeleted && now.difference(createdAt) < editWindow;

  bool isMine(int memberId) =>
      !isSystem && senderType == 'member' && senderId == memberId;

  WorshipChatMessage withStatus(WorshipChatMessageStatus value) =>
      _copy(status: value);

  /// What stays once it is deleted for everyone.
  WorshipChatMessage asDeleted() => _copy(deleted: true);

  /// Its quote, once the quoted message was deleted.
  WorshipChatMessage withQuoteDeleted() => _copy(
    quote: WorshipChatQuote(
      id: quote?.id,
      senderName: quote?.senderName ?? '',
      body: '',
      isDeleted: true,
    ),
  );

  /// The member's own emoji on it, or null.
  String? reactionOf(int memberId) {
    for (final r in reactions) {
      if (r.isBy(memberId)) return r.emoji;
    }
    return null;
  }

  /// The same message with these reactions.
  WorshipChatMessage withReactions(List<ChatReaction> value) =>
      _copy(reactions: value);

  /// The same message with these votes.
  WorshipChatMessage withPoll(ChatPoll value) => _copy(poll: value);

  /// The same message with the text its sender just wrote.
  WorshipChatMessage edited(String newBody, DateTime at, [List<ChatMention>? mentions]) =>
      _copy(body: newBody, editedAt: at, mentions: mentions);

  /// Its quote, once the quoted message got a new text.
  WorshipChatMessage withQuoteBody(String newBody) => _copy(
    quote: WorshipChatQuote(
      id: quote?.id,
      senderName: quote?.senderName ?? '',
      body: newBody,
      isDeleted: quote?.isDeleted ?? false,
      stickerUrl: quote?.stickerUrl,
    ),
  );

  WorshipChatMessage _copy({
    WorshipChatMessageStatus? status,
    WorshipChatQuote? quote,
    bool deleted = false,
    String? body,
    DateTime? editedAt,
    List<ChatReaction>? reactions,
    ChatPoll? poll,
    List<ChatMention>? mentions,
  }) => WorshipChatMessage(
    id: id,
    senderType: senderType,
    senderId: senderId,
    senderName: senderName,
    senderColor: senderColor,
    senderAvatarUrl: senderAvatarUrl,
    body: deleted ? '' : (body ?? this.body),
    hasAttachment: !deleted && hasAttachment,
    createdAt: createdAt,
    status: status ?? this.status,
    senderLabel: senderLabel,
    isSystem: isSystem,
    quote: deleted ? null : (quote ?? this.quote),
    attachments: deleted ? const [] : attachments,
    pendingFiles: deleted ? const [] : pendingFiles,
    isDeleted: deleted || isDeleted,
    canDeleteForEveryone: !deleted && canDeleteForEveryone,
    editedAt: deleted ? null : (editedAt ?? this.editedAt),
    canEdit: !deleted && canEdit,
    sticker: deleted ? null : sticker,
    reactions: deleted ? const [] : (reactions ?? this.reactions),
    poll: deleted ? null : (poll ?? this.poll),
    mentions: deleted ? const [] : (mentions ?? this.mentions),
  );
}

class WorshipChatMessagesPage {
  /// Newest first, as the API sends them.
  final List<WorshipChatMessage> items;
  final bool hasMore;

  const WorshipChatMessagesPage(this.items, {required this.hasMore});
}
