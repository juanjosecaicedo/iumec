/// What the system lets members do among themselves in the chat.
class MemberChatSettings {
  final bool directMessages;
  final bool channels;
  final bool crossChurch;

  const MemberChatSettings({
    this.directMessages = false,
    this.channels = false,
    this.crossChurch = false,
  });

  bool get canStartChats => directMessages || channels;
}
