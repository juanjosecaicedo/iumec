import 'dart:typed_data';

/// A file the member picked to send: song audio or documents, or songs to import.
class WorshipUpload {
  final String name;
  final Uint8List bytes;

  const WorshipUpload({required this.name, required this.bytes});
}

/// What an import left: how many songs were created and which files could not
/// be read. [pdfSupported] is false when the server cannot read PDFs yet.
class WorshipSongImportResult {
  final int imported;
  final List<String> invalid;
  final bool pdfSupported;

  const WorshipSongImportResult({
    required this.imported,
    this.invalid = const [],
    this.pdfSupported = true,
  });
}
