import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_settings.dart';

class MemberReadonlyHeader extends StatelessWidget {
  final MemberFullProfile profile;
  const MemberReadonlyHeader({super.key, required this.profile});

  String _docTypeLabel(BuildContext context, String? raw) {
    return switch (raw) {
      'national_id' => context.tr('Cédula de ciudadanía'),
      'identity_card' => context.tr('Tarjeta de identidad'),
      'passport' => context.tr('Pasaporte'),
      'foreign_id' => context.tr('Cédula de extranjería'),
      'other' => context.tr('Otro'),
      _ => raw?.isNotEmpty == true ? raw! : context.tr('Documento de Identidad'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row(
              context,
              Icons.badge_outlined,
              _docTypeLabel(context, profile.documentType),
              profile.documentNumber,
            ),
            const SizedBox(height: 8),
            _row(
              context,
              Icons.church_outlined,
              context.tr('Iglesia'),
              profile.churchName,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, String val) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: cs.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$label: $val',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
