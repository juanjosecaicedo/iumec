import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Drag a message to the right to answer it, as in WhatsApp. It springs back;
/// past [_trigger] a reply icon fills in and letting go answers it.
class WorshipChatSwipeReply extends StatefulWidget {
  final Widget child;
  final VoidCallback onReply;

  const WorshipChatSwipeReply({
    super.key,
    required this.child,
    required this.onReply,
  });

  @override
  State<WorshipChatSwipeReply> createState() => _WorshipChatSwipeReplyState();
}

class _WorshipChatSwipeReplyState extends State<WorshipChatSwipeReply> {
  static const _trigger = 64.0;
  double _dx = 0;

  void _update(DragUpdateDetails d) {
    final next = (_dx + d.delta.dx).clamp(0.0, _trigger * 1.3);
    if (_dx < _trigger && next >= _trigger) HapticFeedback.selectionClick();
    setState(() => _dx = next);
  }

  void _end(DragEndDetails _) {
    if (_dx >= _trigger) widget.onReply();
    setState(() => _dx = 0);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ready = _dx >= _trigger;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: _update,
      onHorizontalDragEnd: _end,
      onHorizontalDragCancel: () => setState(() => _dx = 0),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          if (_dx > 8)
            Opacity(
              opacity: (_dx / _trigger).clamp(0.0, 1.0),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: ready ? cs.primaryContainer : cs.surfaceContainer,
                child: Icon(
                  Icons.reply,
                  size: 18,
                  color: ready ? cs.primary : cs.onSurfaceVariant,
                ),
              ),
            ),
          AnimatedContainer(
            duration: Duration(milliseconds: _dx == 0 ? 180 : 0),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(_dx, 0, 0),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}
