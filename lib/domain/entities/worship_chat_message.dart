enum WorshipChatMessageStatus { sent, sending, failed }

/// The message another one answers, shortened.
class WorshipChatQuote {
  final String senderName;
  final String body;
  final bool isDeleted;

  const WorshipChatQuote({
    required this.senderName,
    required this.body,
    this.isDeleted = false,
  });
}

class WorshipChatMessage {
  final int id;
  final String senderType;
  final int? senderId;
  final String senderName;
  final String body;
  final bool hasAttachment;
  final DateTime createdAt;
  final WorshipChatMessageStatus status;

  /// Short tag beside the sender's name ("Programa"); null if none.
  final String? senderLabel;

  /// An automatic notice ("Lucía rechazó Coros"), with no sender.
  final bool isSystem;
  final WorshipChatQuote? quote;

  const WorshipChatMessage({
    required this.id,
    required this.senderType,
    required this.senderId,
    required this.senderName,
    required this.body,
    required this.hasAttachment,
    required this.createdAt,
    this.status = WorshipChatMessageStatus.sent,
    this.senderLabel,
    this.isSystem = false,
    this.quote,
  });

  bool isMine(int memberId) =>
      !isSystem && senderType == 'member' && senderId == memberId;

  WorshipChatMessage withStatus(WorshipChatMessageStatus value) =>
      WorshipChatMessage(
        id: id,
        senderType: senderType,
        senderId: senderId,
        senderName: senderName,
        body: body,
        hasAttachment: hasAttachment,
        createdAt: createdAt,
        status: value,
        senderLabel: senderLabel,
        isSystem: isSystem,
        quote: quote,
      );
}

class WorshipChatMessagesPage {
  /// Newest first, as the API sends them.
  final List<WorshipChatMessage> items;
  final bool hasMore;

  const WorshipChatMessagesPage(this.items, {required this.hasMore});
}
