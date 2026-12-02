import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_conflict.dart';
import 'worship_conflict_actions.dart';
import 'worship_conflict_banner.dart';

/// Under the people list: an error, or the conflict notice with its actions.
class WorshipConflictFooter extends StatelessWidget {
  final String? name;
  final WorshipConflict? conflict;
  final String? error;
  final VoidCallback onOther;
  final VoidCallback onForce;

  const WorshipConflictFooter({
    super.key,
    this.name,
    this.conflict,
    this.error,
    required this.onOther,
    required this.onForce,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              context.tr(error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (conflict != null) ...[
          const SizedBox(height: 12),
          WorshipConflictBanner(name: name ?? '', conflict: conflict!),
          const SizedBox(height: 16),
          WorshipConflictActions(onOther: onOther, onForce: onForce),
        ],
      ],
    );
  }
}
