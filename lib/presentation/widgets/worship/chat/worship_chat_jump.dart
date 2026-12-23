import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Finds a message in the reversed list of a chat and scrolls to it. The list
/// only builds what is near the screen, so it moves up a screen at a time
/// until the message is built, then centers it.
class WorshipChatJumper {
  final ScrollController scroll;
  final _keys = <int, GlobalKey>{};

  WorshipChatJumper(this.scroll);

  GlobalKey keyFor(int messageId) =>
      _keys.putIfAbsent(messageId, () => GlobalKey(debugLabel: 'm$messageId'));

  /// Forgets the keys of messages no longer in the list.
  void keep(Iterable<int> ids) {
    final alive = ids.toSet();
    _keys.removeWhere((id, _) => !alive.contains(id));
  }

  Future<bool> reveal(int messageId, {required bool animate}) async {
    for (var step = 0; step < 80; step++) {
      final context = _keys[messageId]?.currentContext;
      if (context != null && context.mounted) {
        await Scrollable.ensureVisible(
          context,
          alignment: 0.5,
          duration: animate ? const Duration(milliseconds: 350) : Duration.zero,
          curve: Curves.easeOutCubic,
        );
        return true;
      }
      if (!scroll.hasClients) return false;
      final position = scroll.position;
      if (position.pixels >= position.maxScrollExtent) return false;
      position.jumpTo(
        math.min(position.pixels + position.viewportDimension * 0.8, position.maxScrollExtent),
      );
      await WidgetsBinding.instance.endOfFrame;
    }
    return false;
  }
}
