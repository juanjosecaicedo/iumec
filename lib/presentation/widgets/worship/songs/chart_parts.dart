import 'package:material_ui/material_ui.dart';

/// The sections of a chart as the reader moves through them: one key per
/// card, the part on screen ([active]) and [jump] to scroll to one.
class ChartParts {
  final ScrollController scroll;
  final active = ValueNotifier<int?>(null);
  final _keys = <GlobalKey>[];

  /// How far below the top of the chart a card's top may be to count as read.
  static const _readLine = 72.0;

  ChartParts(this.scroll) {
    scroll.addListener(_update);
  }

  GlobalKey keyFor(int part) {
    while (_keys.length <= part) {
      _keys.add(GlobalKey());
    }
    return _keys[part];
  }

  Future<void> jump(int part) async {
    final context = part < _keys.length ? _keys[part].currentContext : null;
    if (context == null) return;
    active.value = part;
    await Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  /// The last card whose top has passed the read line.
  void _update() {
    if (!scroll.hasClients) return;
    final viewport = scroll.position.context.storageContext.findRenderObject();
    if (viewport is! RenderBox) return;
    final top = viewport.localToGlobal(Offset.zero).dy + _readLine;
    int? current;
    for (var i = 0; i < _keys.length; i++) {
      final box = _keys[i].currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy <= top) current = i;
    }
    active.value = current ?? (_keys.isEmpty ? null : 0);
  }

  void dispose() {
    scroll.removeListener(_update);
    active.dispose();
  }
}
