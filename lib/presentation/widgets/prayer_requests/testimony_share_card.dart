import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// "Share as testimony" switch, a preview of the testimony and its anonymous option.
class TestimonyShareCard extends StatelessWidget {
  final bool share;
  final bool anonymous;
  final String preview;
  final ValueChanged<bool> onShareChanged;
  final ValueChanged<bool> onAnonymousChanged;

  const TestimonyShareCard({
    super.key,
    required this.share,
    required this.anonymous,
    required this.preview,
    required this.onShareChanged,
    required this.onAnonymousChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Column(
        children: [
          SwitchListTile(
            value: share,
            onChanged: onShareChanged,
            title: Text(context.tr('Compartir como testimonio'),
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text(context.tr('Aparecerá en Testimonios después de que un líder lo apruebe.')),
          ),
          if (share) ...[
            if (preview.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
                ),
                child: Text(preview, maxLines: 3, overflow: TextOverflow.ellipsis),
              ),
            CheckboxListTile(
              value: anonymous,
              onChanged: (v) => onAnonymousChanged(v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(context.tr('Publicarlo de forma anónima'), style: const TextStyle(fontSize: 13.5)),
            ),
          ],
        ],
      ),
    );
  }
}
