import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/metronome_settings.dart';

/// One beat of the bar: its height shows the emphasis (strong, normal, soft or
/// silent) and it turns green while it sounds. Tapping it changes the emphasis.
class MetronomeBeatBar extends StatelessWidget {
  final BeatAccent accent;
  final bool active;
  final int subdivision;

  /// The subdivision sounding in this beat, or null.
  final int? activeSub;
  final VoidCallback? onTap;

  const MetronomeBeatBar({
    super.key,
    required this.accent,
    required this.active,
    this.subdivision = 1,
    this.activeSub,
    this.onTap,
  });

  static String label(BeatAccent a) => switch (a) {
    BeatAccent.strong => 'Fuerte',
    BeatAccent.normal => 'Normal',
    BeatAccent.soft => 'Suave',
    BeatAccent.mute => 'Silencio',
  };

  double get _level => switch (accent) {
    BeatAccent.strong => 1,
    BeatAccent.normal => 0.66,
    BeatAccent.soft => 0.33,
    BeatAccent.mute => 0,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusMd);
    return Semantics(
      button: onTap != null,
      label: context.tr(label(accent)),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  borderRadius: radius,
                  border: Border.all(color: active ? cs.primary : cs.outlineVariant),
                ),
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.antiAlias,
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 120),
                  alignment: Alignment.bottomCenter,
                  heightFactor: _level,
                  widthFactor: 1,
                  child: ColoredBox(color: active ? cs.primary : cs.onSurfaceVariant),
                ),
              ),
            ),
            if (subdivision > 1) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < subdivision; i++)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active && activeSub == i ? cs.primary : cs.outlineVariant,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
