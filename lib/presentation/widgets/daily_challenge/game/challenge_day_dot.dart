import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// One day of the streak: a flame when answered, a shield when a freeze
/// covered it, a ring for today and an empty dot otherwise.
class ChallengeDayDot extends StatelessWidget {
  final String state;
  final String? label;
  final double size;

  const ChallengeDayDot({super.key, required this.state, this.label, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (Color? fill, Color fg, BoxBorder? border, IconData? icon) = switch (state) {
      'answered' => (cs.primaryContainer, cs.primary, null, Icons.local_fire_department_rounded),
      'frozen' => (cs.surfaceContainer, cs.onSurface, Border.all(color: cs.outline), Icons.shield_outlined),
      'today' => (null, cs.onSurface, Border.all(color: cs.onSurface, width: 2), null),
      'rest' => (cs.surfaceContainer, cs.onSurfaceVariant, null, Icons.remove_rounded),
      _ => (null, cs.onSurfaceVariant, Border.all(color: cs.outlineVariant), null),
    };

    return Semantics(
      label: '${label ?? ''} ${context.tr(_stateLabel(state))}',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: fill, shape: BoxShape.circle, border: border),
        child: icon == null
            ? (label == null ? null : Text(label!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg)))
            : Icon(icon, size: size * 0.46, color: fg),
      ),
    );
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
