import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../daily_challenge/adaptive/challenge_breakpoints.dart';

/// Asks the member to confirm the move from one church to another.
class ChurchChangeConfirmSheet extends StatelessWidget {
  final String from;
  final String to;

  const ChurchChangeConfirmSheet({super.key, required this.from, required this.to});

  static Future<bool?> show(BuildContext context,
      {required String from, required String to}) {
    return showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.readable),
      builder: (_) => ChurchChangeConfirmSheet(from: from, to: to),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    Widget line(String label, String value) => Text.rich(
          TextSpan(
            text: '$label ',
            style: TextStyle(color: cs.onSurfaceVariant),
            children: [
              TextSpan(
                text: value,
                style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.tr('¿Cambiar tu iglesia?'),
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          line(context.tr('De:'), from),
          const SizedBox(height: 4),
          line(context.tr('A:'), to),
          const SizedBox(height: 12),
          Text(
            context.tr(
              'Los líderes de ambas sedes recibirán un aviso. Desde ahora verás los eventos, cultos y noticias de tu nueva sede.',
            ),
            style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('church_change_confirm'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.tr('Sí, cambiar iglesia')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.tr('Cancelar')),
          ),
        ],
      ),
    );
  }
}
