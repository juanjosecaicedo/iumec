import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../../design_system.dart';

/// On tablets and computers the picker floats above the message field, next to
/// its button, like in the web panel. A tap outside closes it.
class ChatEmojiPopover extends StatefulWidget {
  final bool open;
  final Object tapGroup;
  final VoidCallback onClose;
  final WidgetBuilder panel;
  final Widget child;

  const ChatEmojiPopover({
    super.key,
    required this.open,
    required this.tapGroup,
    required this.onClose,
    required this.panel,
    required this.child,
  });

  @override
  State<ChatEmojiPopover> createState() => _ChatEmojiPopoverState();
}

class _ChatEmojiPopoverState extends State<ChatEmojiPopover> {
  final _link = LayerLink();
  final _portal = OverlayPortalController();

  void _sync() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (!mounted || widget.open == _portal.isShowing) return;
    widget.open ? _portal.show() : _portal.hide();
  });

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ChatEmojiPopover old) {
    super.didUpdateWidget(old);
    if (old.open != widget.open) _sync();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: _overlay,
        child: TapRegion(groupId: widget.tapGroup, child: widget.child),
      ),
    );
  }

  Widget _overlay(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final height = (MediaQuery.sizeOf(context).height * 0.6).clamp(240.0, 420.0);
    return Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: Alignment.topRight,
        followerAnchor: Alignment.bottomRight,
        offset: const Offset(52, -14),
        child: TapRegion(
          groupId: widget.tapGroup,
          onTapOutside: (_) => widget.onClose(),
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
            },
            child: Material(
              color: cs.surface,
              elevation: 6,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
                side: BorderSide(color: cs.outlineVariant),
              ),
              child: SizedBox(width: 360, height: height, child: widget.panel(context)),
            ),
          ),
        ),
      ),
    );
  }
}
