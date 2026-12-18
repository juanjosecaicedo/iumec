/// A file sent in a chat, as the server keeps it.
class WorshipChatAttachment {
  final int id;
  final String fileName;
  final int fileSize;

  /// "image", "document" or "audio".
  final String fileType;
  final String url;

  const WorshipChatAttachment({
    required this.id,
    required this.fileName,
    required this.fileSize,
    required this.fileType,
    required this.url,
  });

  bool get isImage => fileType == 'image';
}
