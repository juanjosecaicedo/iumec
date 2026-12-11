import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// The hint button, with what the next hint costs, and the last error.
class WsGameActions extends StatelessWidget {
  final bool busy;
  final int? nextCost;
  final String? error;
  final VoidCallback onHint;

  const WsGameActions({super.key, required this.busy, required this.nextCost, required this.error, required this.onHint});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = nextCost == null
        ? context.tr('Pista')
        : context.tr('Pista (−{n} pts)').replaceAll('{n}', '$nextCost');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          Text(error!, style: TextStyle(color: cs.error, fontSize: 13)),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          onPressed: busy ? null : onHint,
          icon: const Icon(Icons.lightbulb_outline_rounded),
          label: Text(label),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
      ],
    );
  }
}
