import 'package:file_picker/file_picker.dart';
import '../../domain/entities/worship_upload.dart';

/// Song files the API accepts (25 MB each).
const songFileExtensions = [
  'mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac', //
  'pdf', 'doc', 'docx', 'txt', 'rtf', 'md', //
  'png', 'jpg', 'jpeg', 'webp', //
];

/// Files a song can be imported from (5 MB each, 40 at a time).
const songImportExtensions = [
  'cho', 'crd', 'chopro', 'chordpro', 'pro', 'txt', 'pdf', //
];

/// What the member picked: the accepted files, read into memory, and the
/// names of the ones skipped for their type.
typedef PickedWorshipFiles = ({List<WorshipUpload> files, List<String> skipped});

/// Opens the system picker. Android has no MIME type for ChordPro, so any file
/// can be chosen and the extension is checked here instead.
Future<PickedWorshipFiles> pickWorshipFiles(List<String> extensions) async {
  final picked = await FilePicker.pickFiles(type: FileType.any);
  final files = <WorshipUpload>[];
  final skipped = <String>[];
  for (final f in picked) {
    final ext = f.name.contains('.') ? f.name.split('.').last.toLowerCase() : '';
    if (extensions.contains(ext)) {
      files.add(WorshipUpload(name: f.name, bytes: await f.readAsBytes()));
    } else {
      skipped.add(f.name);
    }
  }
  return (files: files, skipped: skipped);
}
