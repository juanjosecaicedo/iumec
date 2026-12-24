import 'package:material_ui/material_ui.dart';

/// One option of the menu under the message.
class ChatOverlayItem<T> {
  final T value;
  final IconData icon;
  final String label;
  final bool danger;

  const ChatOverlayItem(this.value, this.icon, this.label, {this.danger = false});
}

/// What the member chose: an emoji, «+», or one of the options.
class ChatOverlayPick<T> {
  final String? emoji;
  final bool more;
  final T? action;

  const ChatOverlayPick({this.emoji, this.more = false, this.action});
}
