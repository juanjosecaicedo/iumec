/// The API keeps one text (max 255): "Viaje: Estaré fuera…".
String composeDeclineReason(String? reason, String note) {
  final text = note.trim();
  final joined = reason == null
      ? text
      : (text.isEmpty ? reason : '$reason: $text');
  return joined.length > 255 ? joined.substring(0, 255) : joined;
}
