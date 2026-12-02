import 'package:material_ui/material_ui.dart';

enum WorshipTone { neutral, positive, negative }

/// Small status pill of the worship module. Green only means "good / active",
/// red only means "declined / problem"; everything else stays neutral gray.
class WorshipBadge extends StatelessWidget {
  final String label;
  final WorshipTone tone;
  final IconData? icon;

  const WorshipBadge(
    this.label, {
    super.key,
    this.tone = WorshipTone.neutral,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      WorshipTone.positive => (cs.primaryContainer, cs.onPrimaryContainer),
      WorshipTone.negative => (cs.errorContainer, cs.onErrorContainer),
      WorshipTone.neutral => (cs.surfaceContainer, cs.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
