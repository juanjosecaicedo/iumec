/// Whose people a list shows or changes.
enum ChatPeopleKind {
  /// A team's people, managed by its leaders.
  team,

  /// A channel's people, managed by whoever created it.
  channel,

  /// Anyone the member may write to one to one.
  direct,

  /// People to choose for a channel that does not exist yet.
  newChannel,
}

class ChatPeopleTarget {
  final ChatPeopleKind kind;

  /// The team or the channel's conversation; 0 when there is none.
  final int id;

  const ChatPeopleTarget.team(this.id) : kind = ChatPeopleKind.team;
  const ChatPeopleTarget.channel(this.id) : kind = ChatPeopleKind.channel;
  const ChatPeopleTarget.direct() : kind = ChatPeopleKind.direct, id = 0;
  const ChatPeopleTarget.newChannel()
    : kind = ChatPeopleKind.newChannel,
      id = 0;
}
