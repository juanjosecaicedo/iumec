import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/chat_sticker.dart';
import '../../../../domain/entities/worship_chat_message.dart';

/// What a message can open without passing it down every widget: the quoted
/// message, the profile of who wrote it, and the sticker the bar sends.
class WorshipChatScope extends InheritedWidget {
  final ValueChanged<int>? onJumpTo;
  final ValueChanged<int>? onOpenProfile;
  final ValueChanged<ChatSticker>? onSticker;
  final ValueChanged<WorshipChatMessage>? onShowReactions;

  /// The member who reads, to tint their own reactions.
  final int? memberId;

  const WorshipChatScope({
    super.key,
    this.onJumpTo,
    this.onOpenProfile,
    this.onSticker,
    this.onShowReactions,
    this.memberId,
    required super.child,
  });

  static WorshipChatScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WorshipChatScope>();

  @override
  bool updateShouldNotify(WorshipChatScope old) =>
      old.onJumpTo != onJumpTo ||
      old.onOpenProfile != onOpenProfile ||
      old.onSticker != onSticker ||
      old.onShowReactions != onShowReactions ||
      old.memberId != memberId;
}
