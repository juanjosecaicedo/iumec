/// Shows only the end of a document number: its last 4 digits, or half of a
/// very short one.
String maskDocument(String document) {
  final visible = document.length > 4 ? 4 : document.length ~/ 2;
  return '••••${document.substring(document.length - visible)}';
}
