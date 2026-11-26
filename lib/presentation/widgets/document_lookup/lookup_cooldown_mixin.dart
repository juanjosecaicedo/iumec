import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// Blocks the document step for a minute after too many attempts.
mixin LookupCooldownMixin<T extends StatefulWidget> on State<T> {
  bool rateLimited = false;
  int cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void startCooldown() {
    setState(() {
      rateLimited = true;
      cooldownSeconds = 60;
    });
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => cooldownSeconds--);
      if (cooldownSeconds <= 0) {
        timer.cancel();
        setState(() => rateLimited = false);
      }
    });
  }
}
