import 'package:material_ui/material_ui.dart';

/// Calls [onResume] when the app comes back to the front, to fetch once what
/// arrived while it was in the background (the WebSocket is closed then).
class WorshipChatResume with WidgetsBindingObserver {
  final VoidCallback onResume;

  WorshipChatResume(this.onResume);

  void start() => WidgetsBinding.instance.addObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResume();
  }

  void dispose() => WidgetsBinding.instance.removeObserver(this);
}
