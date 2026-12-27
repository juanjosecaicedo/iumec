import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/game_feel.dart';

/// A label with a − n + control.
class FriendStepperRow extends StatelessWidget {
  final Color tone;
  final String title;
  final String subtitle;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const FriendStepperRow({
    super.key,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    Widget step(IconData icon, String label, int next) => IconButton(
          tooltip: context.tr(label),
          onPressed: next < min || next > max
              ? null
              : () {
                  GameFeel.solo(GameSound.snap);
                  onChanged(next);
                },
          icon: Icon(icon, size: 24),
          style: IconButton.styleFrom(
            fixedSize: const Size.square(46),
            backgroundColor: tone,
            foregroundColor: Colors.white,
            disabledBackgroundColor: c.soft,
            disabledForegroundColor: c.muted,
          ),
        );

    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: GamePalette.text(16, weight: FontWeight.w700, color: c.ink)),
          Text(subtitle, style: GamePalette.text(13, color: c.muted)),
        ]),
      ),
      const SizedBox(width: 12),
      step(Icons.remove, 'Menos', value - 1),
      SizedBox(
        width: 48,
        child: Semantics(
          liveRegion: true,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text('$value', style: GamePalette.title(24, color: c.ink))),
        ),
      ),
      step(Icons.add, 'Más', value + 1),
    ]);
  }
}
