import 'package:flutter/gestures.dart';

/// A pan recognizer that wins the gesture arena as soon as the finger touches
/// the grid. Without it, the screen's scroll view claims vertical and diagonal
/// drags first (its slop is half the pan's), so words could not be selected.
class WsDragRecognizer extends PanGestureRecognizer {
  WsDragRecognizer({super.debugOwner});

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  String get debugDescription => 'word search drag';
}
