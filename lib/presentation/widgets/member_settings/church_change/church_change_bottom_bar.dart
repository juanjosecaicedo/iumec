import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// The pinned "Continuar" button of the church change screen.
class ChurchChangeBottomBar extends StatelessWidget {
  final bool busy;
  final VoidCallback? onContinue;

  const ChurchChangeBottomBar({super.key, required this.busy, this.onContinue});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outline)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: FilledButton(
          key: const ValueKey('church_change_continue'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: onContinue,
          child: busy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.tr('Continuar')),
        ),
      ),
    );
  }
}
