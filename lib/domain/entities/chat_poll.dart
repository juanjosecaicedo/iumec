/// Who voted for an option: always shown, as in WhatsApp.
class ChatPollVote {
  final String senderType; // 'member' or 'user'
  final int senderId;
  final String name;
  final String? avatarUrl;
  final String? color;
  final DateTime? votedAt;

  const ChatPollVote({
    required this.senderType,
    required this.senderId,
    required this.name,
    this.avatarUrl,
    this.color,
    this.votedAt,
  });

  bool isBy(int? memberId) => senderType == 'member' && senderId == memberId;
  String get who => '$senderType:$senderId';
}

class ChatPollOption {
  final int id;
  final String text;
  final List<ChatPollVote> votes;

  const ChatPollOption({required this.id, required this.text, this.votes = const []});

  ChatPollOption withVotes(List<ChatPollVote> value) => ChatPollOption(id: id, text: text, votes: value);
}

/// A question with options sent as a chat message.
class ChatPoll {
  final int id;
  final String question;
  final bool allowsMultiple;
  final List<ChatPollOption> options;

  const ChatPoll({required this.id, required this.question, required this.allowsMultiple, required this.options});

  static const maxOptions = 12;

  /// Options the member chose.
  List<int> mine(int? memberId) =>
      [for (final o in options) if (o.votes.any((v) => v.isBy(memberId))) o.id];

  /// People who voted (with several answers, a person counts once).
  int get voters => {for (final o in options) for (final v in o.votes) v.who}.length;

  /// Tapping an option: picks it or takes it back; with one answer, replaces the earlier one.
  List<int> toggle(List<int> current, int optionId) {
    if (current.contains(optionId)) return [...current]..remove(optionId);
    return allowsMultiple ? [...current, optionId] : [optionId];
  }

  /// The poll with the member's vote already applied, to show it at once.
  ChatPoll withVote(List<int> optionIds, {required int memberId, required String name}) => ChatPoll(
    id: id,
    question: question,
    allowsMultiple: allowsMultiple,
    options: [
      for (final o in options)
        o.withVotes([
          ...o.votes.where((v) => !v.isBy(memberId)),
          if (optionIds.contains(o.id))
            ChatPollVote(senderType: 'member', senderId: memberId, name: name, votedAt: DateTime.now()),
        ]),
    ],
  );

  /// Compares votes, to know whether a refreshed message changed.
  String get key => [for (final o in options) '${o.id}=${(o.votes.map((v) => v.who).toList()..sort()).join(',')}'].join(';');
}

/// A message pinned at the top of the chat.
class ChatPin {
  final int id;
  final String type;
  final String body;
  final String? senderName;

  const ChatPin({required this.id, required this.type, required this.body, this.senderName});
}

/// The pinned messages of a chat, newest first, and whether the member may pin.
class ChatPins {
  final List<ChatPin> pinned;
  final bool canPin;

  const ChatPins({this.pinned = const [], this.canPin = false});

  static const none = ChatPins();

  bool has(int messageId) => pinned.any((p) => p.id == messageId);

  ChatPins withPinned(List<ChatPin> value) => ChatPins(pinned: value, canPin: canPin);
}

/// How long a message stays pinned.
enum ChatPinDuration {
  day('24h'),
  week('7d'),
  month('30d');

  final String api;
  const ChatPinDuration(this.api);
}
