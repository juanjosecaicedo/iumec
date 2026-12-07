import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'challenge_dashed_ring.dart';
import 'challenge_glyph.dart';

/// One day of the streak, as in the design: green when answered, a dashed ring
/// when a freeze covered it, a dark ring for today and gray when there was no
/// question. With a [label] (the month calendar) it shows the day number;
/// without one (the week strip) answered and covered days show their icon.
class ChallengeDayDot extends StatelessWidget {
  final String state;
  final String? label;
  final double size;

  const ChallengeDayDot({super.key, required this.state, this.label, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (Color? fill, Color fg, BoxBorder? border) = switch (state) {
      'answered' => (cs.primaryContainer, cs.primary, null),
      'frozen' => (null, cs.onSurface, null),
      'today' => (null, cs.onSurface, Border.all(color: cs.onSurface, width: 2)),
      'rest' => (cs.surfaceContainer, cs.onSurfaceVariant, null),
      _ => (null, cs.outline, null),
    };
    final glyph = switch (state) {
      'answered' => ChallengeGlyphKind.flame,
      'frozen' => ChallengeGlyphKind.shield,
      _ => null,
    };

    Widget? content;
    if (label != null) {
      content = Text(label!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg));
    } else if (glyph != null) {
      content = ChallengeGlyph(glyph, size: size * 0.44, color: fg);
    }

    Widget dot = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle, border: border),
      child: content,
    );
    if (state == 'frozen') dot = ChallengeDashedRing(color: cs.onSurfaceVariant, child: dot);

    return Semantics(label: '${label ?? ''} ${context.tr(_stateLabel(state))}', child: dot);
  }

  static String _stateLabel(String state) => switch (state) {
        'answered' => 'Respondido',
        'frozen' => 'Protegido',
        'today' => 'Hoy',
        'rest' => 'Sin pregunta',
        'upcoming' => 'Próximamente',
        _ => 'Sin responder',
      };
}
