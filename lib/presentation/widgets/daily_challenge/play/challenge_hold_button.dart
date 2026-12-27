import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/game_feel.dart';
import 'challenge_hold_face.dart';

/// Sends the only attempt of a question: held until it fills up, so it never
/// goes by accident. With the keyboard or a screen reader one press is enough.
class ChallengeHoldButton extends StatefulWidget {
  /// What to do first, while there is nothing to send.
  final String idleLabel;
  final String label;
  final bool ready;
  final bool busy;
  final String note;
  final VoidCallback onDone;

  const ChallengeHoldButton({super.key, required this.idleLabel, required this.label, required this.ready, required this.busy, required this.note, required this.onDone});

  @override
  State<ChallengeHoldButton> createState() => _ChallengeHoldButtonState();
}

class _ChallengeHoldButtonState extends State<ChallengeHoldButton> with SingleTickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(vsync: this, duration: const Duration(milliseconds: 700), reverseDuration: const Duration(milliseconds: 150))
    ..addStatusListener((s) => s == AnimationStatus.completed ? _send() : null);
  bool _short = false;

  bool get _active => widget.ready && !widget.busy;

  void _press() {
    if (!_active) return;
    GameFeel.play(GameSound.hold);
    GameFeel.tick();
    _fill.forward(from: 0);
  }

  void _release() {
    if (!_fill.isAnimating || _fill.status == AnimationStatus.reverse) return;
    _fill.reverse();
    setState(() => _short = true);
  }

  void _send() {
    if (!_active) return;
    setState(() => _short = false);
    widget.onDone();
  }

  @override
  void didUpdateWidget(ChallengeHoldButton old) {
    super.didUpdateWidget(old);
    // It could not be sent: ready to be held again.
    if (old.busy && !widget.busy) _fill.value = 0;
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dawn = LuminaFaithDesignSystem.dawn(context);
    final label = widget.busy ? 'Veamos…' : widget.ready ? widget.label : widget.idleLabel;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(
        context.tr(_short && _active ? 'Un poco más: mantén presionado hasta que se llene' : widget.note),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
      ),
      const SizedBox(height: 8),
      Semantics(
        button: true,
        enabled: _active,
        onTap: _active ? _send : null,
        child: FocusableActionDetector(
          enabled: _active,
          mouseCursor: _active ? SystemMouseCursors.click : MouseCursor.defer,
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            _send();
            return null;
          })},
          child: Listener(
            onPointerDown: (_) => _press(),
            onPointerUp: (_) => _release(),
            onPointerCancel: (_) => _release(),
            child: ChallengeHoldFace(fill: _fill, label: context.tr(label), active: widget.ready, dawn: dawn),
          ),
        ),
      ),
    ]);
  }
}
