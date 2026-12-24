/// A sticker as a message keeps it: it still shows if the church deletes it.
class ChatSticker {
  final int id;
  final String name;
  final String url;

  const ChatSticker({required this.id, required this.name, required this.url});
}

/// A set of stickers the church offers, shown as one tab.
class ChatStickerPack {
  final int id;
  final String name;
  final List<ChatSticker> stickers;

  const ChatStickerPack({
    required this.id,
    required this.name,
    required this.stickers,
  });
}
