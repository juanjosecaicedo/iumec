import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// The one-line reminder left after a visitor closes the benefits card.
/// Tapping the text opens the full card again.
class HomeGuestCompactCard extends StatelessWidget {
  final VoidCallback onIdentify;
  final VoidCallback onExpand;

  const HomeGuestCompactCard({super.key, required this.onIdentify, required this.onExpand});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg);
    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: cs.outlineVariant)),
      child: InkWell(
        borderRadius: radius,
        onTap: onExpand,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.emoji_events_outlined, size: 20, color: cs.onSurface),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(style: TextStyle(fontSize: 13, height: 1.35, color: cs.onSurface), children: [
                  TextSpan(text: context.tr('Identifícate'), style: const TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(text: ' ${context.tr('para jugar el reto de hoy, la sopa bíblica y más.')}'),
                ]),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: onIdentify, child: Text(context.tr('Entrar'))),
          ]),
        ),
      ),
    );
  }
}
