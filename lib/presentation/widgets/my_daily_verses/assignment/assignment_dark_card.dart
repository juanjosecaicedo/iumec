import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// The dark card that holds an assignment waiting for the member: a label,
/// an optional status badge and the state's content.
class AssignmentDarkCard extends StatelessWidget {
  final String? badge;
  final List<Widget> children;

  const AssignmentDarkCard({super.key, this.badge, required this.children});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: context.tr('Tu asignación'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: cs.inverseSurface, borderRadius: BorderRadius.circular(20)),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: cs.onInverseSurface),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('TU ASIGNACIÓN'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: cs.onInverseSurface.withValues(alpha: 0.8)),
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(10)),
                      child: Text(badge!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onPrimaryContainer)),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              for (final (i, child) in children.indexed) ...[
                if (i > 0) const SizedBox(height: 14),
                child,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The light button on the dark card (the card's main action).
class AssignmentLightButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const AssignmentLightButton({super.key, required this.label, this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // On the inverse surface the default tonal button would vanish.
    final style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(50),
      backgroundColor: cs.surface,
      foregroundColor: cs.onSurface,
    );
    return icon == null
        ? FilledButton(style: style, onPressed: onPressed, child: Text(label))
        : FilledButton.icon(style: style, onPressed: onPressed, icon: Icon(icon, size: 18), label: Text(label));
  }
}
