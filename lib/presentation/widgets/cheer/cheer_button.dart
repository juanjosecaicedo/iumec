import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'cheer_burst.dart';

/// A pill with an emoji to join in ("I'm praying", "Glory to God"). Joining
/// makes the emoji jump and throws confetti; leaving is silent.
class CheerButton extends StatefulWidget {
  final String emoji;
  final String label;
  final bool isActive;

  /// Its colors until it is active: each card has its own surface.
  final Color background;
  final Color foreground;

  /// Null while it is being saved.
  final VoidCallback? onPressed;

  const CheerButton({
    super.key,
    required this.emoji,
    required this.label,
    required this.isActive,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  @override
  State<CheerButton> createState() => _CheerButtonState();
}

class _CheerButtonState extends State<CheerButton> with SingleTickerProviderStateMixin {
  static final _jump = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.6), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.6, end: 0.9), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 0.9, end: 1), weight: 30),
  ]);

  late final _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  int _plays = 0;

  void _press() {
    if (!widget.isActive) {
      HapticFeedback.lightImpact();
      if (!MediaQuery.disableAnimationsOf(context)) _pop.forward(from: 0);
      setState(() => _plays++);
    }
    widget.onPressed!();
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final background = widget.isActive ? cs.primaryContainer : widget.background;
    final foreground = widget.isActive ? cs.primary : widget.foreground;
    return CheerBurst(
      emoji: widget.emoji,
      playKey: _plays,
      child: Semantics(
        toggled: widget.isActive,
        child: FilledButton.icon(
          onPressed: widget.onPressed == null ? null : _press,
          style: FilledButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            // On a computer the button would lose 8 px.
            visualDensity: VisualDensity.standard,
            shape: const StadiumBorder(),
            backgroundColor: background,
            foregroundColor: foreground,
            disabledBackgroundColor: background,
            disabledForegroundColor: foreground,
            textStyle: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600),
          ),
          icon: ExcludeSemantics(
            child: ScaleTransition(
              scale: _jump.animate(_pop),
              child: Text(widget.emoji, style: const TextStyle(fontSize: 17, height: 1)),
            ),
          ),
          label: Text(widget.label),
        ),
      ),
    );
  }
}
