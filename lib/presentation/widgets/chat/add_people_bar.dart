import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/team_candidates_provider.dart';

class AddPeopleBar extends StatelessWidget {
  final TeamCandidatesProvider provider;
  final VoidCallback onSave;

  const AddPeopleBar({super.key, required this.provider, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final n = provider.selectedCount;
        final error = provider.items.isEmpty ? null : provider.error;
        final label = switch (n) {
          0 => context.tr('Elige a quién agregar'),
          1 => context.tr('Agregar 1 persona'),
          _ => context.tr('Agregar {count} personas').replaceAll('{count}', '$n'),
        };
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      context.tr(error),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                FilledButton(
                  onPressed: n == 0 || provider.saving ? null : onSave,
                  child: provider.saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(label),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
