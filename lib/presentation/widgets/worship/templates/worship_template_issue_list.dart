import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_template_plan_result.dart';

/// A titled list of people or positions the template left out or flagged.
class WorshipTemplateIssueList extends StatelessWidget {
  final String title;
  final List<WorshipTemplateIssue> issues;
  final bool destructive;

  const WorshipTemplateIssueList({
    super.key,
    required this.title,
    required this.issues,
    this.destructive = false,
  });

  String _line(BuildContext context, WorshipTemplateIssue i) {
    final who = [i.fullName, i.positionName].whereType<String>().join(' · ');
    final reason = switch (i.reason) {
      'unavailable' => context.tr('No disponible'),
      'busy' => context.tr('Ocupado en otro servicio'),
      final r? => r,
      _ => null,
    };
    return reason == null ? who : '$who — $reason';
  }

  @override
  Widget build(BuildContext context) {
    if (issues.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(title),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: destructive ? cs.error : cs.onSurface,
            ),
          ),
          for (final i in issues)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _line(context, i),
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}
