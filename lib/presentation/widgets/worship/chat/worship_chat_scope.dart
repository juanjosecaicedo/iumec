import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/chat_sticker.dart';

/// What a message can open without passing it down every widget: the quoted
/// message, the profile of who wrote it, and the sticker the bar sends.
class WorshipChatScope extends InheritedWidget {
  final ValueChanged<int>? onJumpTo;
  final ValueChanged<int>? onOpenProfile;
  final ValueChanged<ChatSticker>? onSticker;

  const WorshipChatScope({
    super.key,
    this.onJumpTo,
    this.onOpenProfile,
    this.onSticker,
    required super.child,
  });

  static WorshipChatScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WorshipChatScope>();

  @override
  bool updateShouldNotify(WorshipChatScope old) =>
      old.onJumpTo != onJumpTo ||
      old.onOpenProfile != onOpenProfile ||
      old.onSticker != onSticker;
}
