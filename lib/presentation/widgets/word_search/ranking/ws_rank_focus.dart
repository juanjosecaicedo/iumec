import 'package:material_ui/material_ui.dart';

/// Scrolls the member's row into the middle of the screen when the ranking
/// opens or changes ([focusId]), since a list of 20 players may leave it below
/// the fold. [builder] receives the key to put on that row.
class WsRankFocus extends StatefulWidget {
  final Object focusId;
  final Widget Function(GlobalKey meKey) builder;

  const WsRankFocus({super.key, required this.focusId, required this.builder});

  @override
  State<WsRankFocus> createState() => _WsRankFocusState();
}

class _WsRankFocusState extends State<WsRankFocus> {
  final _meKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _focus();
  }

  @override
  void didUpdateWidget(WsRankFocus old) {
    super.didUpdateWidget(old);
    if (old.focusId != widget.focusId) _focus();
  }

  void _focus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _meKey.currentContext;
      if (!mounted || target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(_meKey);
}
