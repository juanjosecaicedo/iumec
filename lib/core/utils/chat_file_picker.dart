import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/entities/worship_upload.dart';

enum ChatFileSource { gallery, camera, documents }

/// What the server takes per message and per file.
const chatMaxFiles = 5;
const chatMaxFileBytes = 4 * 1024 * 1024;

const chatImageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
const chatDocumentExtensions = [
  'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'csv', 'rtf', //
  'mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac', //
  ...chatImageExtensions,
];

final _picker = ImagePicker();

/// Phones and tablets with a camera the picker can use.
bool get canTakeChatPhoto => _picker.supportsImageSource(ImageSource.camera);

String chatFileExtension(String name) =>
    name.contains('.') ? name.split('.').last.toLowerCase() : '';

bool isChatImageName(String name) =>
    chatImageExtensions.contains(chatFileExtension(name));

/// The files picked, read into memory, and the names of the ones skipped for
/// their type or size. Photos are reduced so they fit the server's limit.
Future<({List<WorshipUpload> files, List<String> skipped})> pickChatFiles(
  ChatFileSource source,
) async {
  final picked = <(String, Future<List<int>> Function())>[];
  switch (source) {
    case ChatFileSource.gallery:
      for (final f in await _picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 2048,
        maxHeight: 2048,
      )) {
        picked.add((_withExtension(f.name), f.readAsBytes));
      }
    case ChatFileSource.camera:
      final f = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 2048,
        maxHeight: 2048,
      );
      if (f != null) picked.add((_withExtension(f.name), f.readAsBytes));
    case ChatFileSource.documents:
      for (final f in await FilePicker.pickFiles(type: FileType.any)) {
        picked.add((f.name, f.readAsBytes));
      }
  }
  final files = <WorshipUpload>[];
  final skipped = <String>[];
  for (final (name, read) in picked) {
    if (!chatDocumentExtensions.contains(chatFileExtension(name))) {
      skipped.add(name);
      continue;
    }
    final bytes = await read();
    if (bytes.length > chatMaxFileBytes) {
      skipped.add(name);
    } else {
      files.add(WorshipUpload(name: name, bytes: Uint8List.fromList(bytes)));
    }
  }
  return (files: files, skipped: skipped);
}

String _withExtension(String name) =>
    chatFileExtension(name).isEmpty ? '$name.jpg' : name;

/// "820 KB", "3,4 MB".
String formatChatFileSize(int bytes) {
  if (bytes < 1024 * 1024) return '${(bytes / 1024).ceil()} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
