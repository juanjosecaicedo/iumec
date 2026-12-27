import 'package:material_ui/material_ui.dart';

/// Set when a challenge shows in the right pane beside the list (tablets and
/// computers): closing it or opening a rematch changes the pane instead of
/// popping or replacing a screen.
class FriendPaneScope extends InheritedWidget {
  final ValueChanged<int> onOpen;
  final VoidCallback onClose;

  const FriendPaneScope({super.key, required this.onOpen, required this.onClose, required super.child});

  static FriendPaneScope? _of(BuildContext context) => context.getInheritedWidgetOfExactType<FriendPaneScope>();

  static bool inPane(BuildContext context) => _of(context) != null;

  /// Shows challenge [id] in the pane; false when there is no pane.
  static bool open(BuildContext context, int id) {
    final scope = _of(context);
    scope?.onOpen(id);
    return scope != null;
  }

  /// Empties the pane; false when there is no pane (then pop the screen).
  static bool close(BuildContext context) {
    final scope = _of(context);
    scope?.onClose();
    return scope != null;
  }

  @override
  bool updateShouldNotify(FriendPaneScope oldWidget) => false;
}
